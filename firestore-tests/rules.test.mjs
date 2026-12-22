import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import { after, before, beforeEach, test } from 'node:test';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  collection,
  deleteDoc,
  doc,
  getDoc,
  getDocs,
  serverTimestamp,
  setDoc,
  Timestamp,
  updateDoc,
  orderBy,
  query,
  where,
} from 'firebase/firestore';

const projectId = 'demo-dr-mustafa-rules';
const clinicPath = 'clinics/dr_mustafa';
let testEnvironment;

before(async () => {
  const rules = await readFile(new URL('../firestore.rules', import.meta.url), 'utf8');
  testEnvironment = await initializeTestEnvironment({
    projectId,
    firestore: { rules },
  });
});

beforeEach(async () => {
  await testEnvironment.clearFirestore();
  await testEnvironment.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();
    await setDoc(doc(db, clinicPath), {
      nameAr: 'عيادة د. مصطفى',
      nameEn: 'Dr Mustafa Dental Clinic',
    });
    await setDoc(doc(db, `${clinicPath}/services/checkup`), {
      active: true,
      sortOrder: 1,
    });
    await setDoc(doc(db, `${clinicPath}/services/hidden`), {
      active: false,
      sortOrder: 2,
    });
    await setDoc(doc(db, `${clinicPath}/admins/doctor`), { enabled: true });
    await setDoc(doc(db, `${clinicPath}/gallery/clinic-interior`), {
      active: true,
      imageApproved: true,
      category: 'clinic',
      sortOrder: 1,
      titleEn: 'Clinic interior',
    });
    await setDoc(doc(db, `${clinicPath}/gallery/service-checkup-1`), {
      active: true,
      imageApproved: true,
      category: 'service',
      serviceId: 'checkup',
      sortOrder: 2,
      titleEn: 'Dental check-up 1',
      imageUrl: 'https://images.example/checkup.jpg',
    });
    await setDoc(doc(db, `${clinicPath}/gallery/before-after`), {
      active: true,
      imageApproved: true,
      category: 'before_after',
      sortOrder: 2,
      titleEn: 'Patient case photo',
    });
  });
});

after(async () => {
  await testEnvironment?.cleanup();
});

function pendingAppointment(patientUid = 'patient') {
  return {
    patientUid,
    serviceId: 'checkup',
    preferredStart: Timestamp.fromDate(new Date(Date.now() + 60 * 60 * 1000)),
    status: 'pending',
    createdAt: serverTimestamp(),
  };
}

test('clinic profile and active services are public; inactive services are hidden', async () => {
  const db = testEnvironment.unauthenticatedContext().firestore();
  await assertSucceeds(getDoc(doc(db, clinicPath)));
  await assertSucceeds(getDoc(doc(db, `${clinicPath}/services/checkup`)));
  await assertFails(getDoc(doc(db, `${clinicPath}/services/hidden`)));
  await assertFails(getDocs(collection(db, `${clinicPath}/appointments`)));
});

test('legacy root collections stay private in the new scoped app', async () => {
  const db = testEnvironment.unauthenticatedContext().firestore();
  await assertFails(getDocs(collection(db, 'Appointments')));
  await assertFails(getDocs(collection(db, 'contact_messages')));
  await assertFails(getDocs(collection(db, 'services')));
  await assertFails(getDoc(doc(db, 'settings/clinic')));
});

test('only approved clinic and service images are public', async () => {
  const db = testEnvironment.unauthenticatedContext().firestore();
  await assertSucceeds(
    getDoc(doc(db, `${clinicPath}/gallery/clinic-interior`)),
  );
  await assertSucceeds(
    getDoc(doc(db, `${clinicPath}/gallery/service-checkup-1`)),
  );
  await assertFails(
    getDoc(doc(db, `${clinicPath}/gallery/before-after`)),
  );
  const approvedGallery = await assertSucceeds(
    getDocs(
      query(
        collection(db, `${clinicPath}/gallery`),
        where('active', '==', true),
        where('imageApproved', '==', true),
        where('category', 'in', ['clinic', 'service']),
        orderBy('sortOrder'),
      ),
    ),
  );
  assert.equal(approvedGallery.size, 2);
});

test('patients can create a future pending request for themselves only', async () => {
  const db = testEnvironment.authenticatedContext('patient').firestore();
  await assertSucceeds(
    setDoc(
      doc(db, `${clinicPath}/appointments/patient-request`),
      pendingAppointment(),
    ),
  );
  await assertFails(
    setDoc(
      doc(db, `${clinicPath}/appointments/other-patient-request`),
      pendingAppointment('someone-else'),
    ),
  );
  await assertFails(
    setDoc(doc(db, `${clinicPath}/appointments/inactive-service`), {
      ...pendingAppointment(),
      serviceId: 'hidden',
    }),
  );
});

test('patients can read and delete their own request, but not another patient request', async () => {
  await testEnvironment.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();
    await setDoc(
      doc(db, `${clinicPath}/appointments/owned`),
      pendingAppointment('patient'),
    );
    await setDoc(
      doc(db, `${clinicPath}/appointments/private`),
      pendingAppointment('someone-else'),
    );
  });

  const db = testEnvironment.authenticatedContext('patient').firestore();
  await assertSucceeds(getDoc(doc(db, `${clinicPath}/appointments/owned`)));
  await assertFails(getDoc(doc(db, `${clinicPath}/appointments/private`)));
  await assertSucceeds(deleteDoc(doc(db, `${clinicPath}/appointments/owned`)));
  await assertFails(deleteDoc(doc(db, `${clinicPath}/appointments/private`)));
});

test('appointment contact matches the owner profile and is restricted to owner and clinic staff', async () => {
  await testEnvironment.withSecurityRulesDisabled(async (context) => {
    await setDoc(doc(context.firestore(), 'users/patient'), {
      email: 'patient@example.com', displayName: 'Patient',
    });
  });
  const patient = testEnvironment.authenticatedContext('patient').firestore();
  const reference = doc(patient, `${clinicPath}/appointments/contact`);
  const appointment = {
    ...pendingAppointment(), patientName: 'Patient', patientEmail: 'patient@example.com',
  };
  await assertSucceeds(setDoc(reference, appointment));
  await assertFails(setDoc(doc(patient, `${clinicPath}/appointments/spoofed`), {
    ...appointment, patientEmail: 'other@example.com',
  }));
  const stranger = testEnvironment.authenticatedContext('stranger').firestore();
  await assertFails(getDoc(doc(stranger, `${clinicPath}/appointments/contact`)));
  const admin = testEnvironment.authenticatedContext('doctor').firestore();
  await assertSucceeds(getDoc(doc(admin, `${clinicPath}/appointments/contact`)));
});

test('only an enabled clinic admin can update appointment status', async () => {
  await testEnvironment.withSecurityRulesDisabled(async (context) => {
    await setDoc(
      doc(context.firestore(), `${clinicPath}/appointments/review`),
      pendingAppointment(),
    );
  });

  const patientDb = testEnvironment.authenticatedContext('patient').firestore();
  await assertFails(
    updateDoc(doc(patientDb, `${clinicPath}/appointments/review`), {
      status: 'confirmed',
      updatedAt: serverTimestamp(),
    }),
  );

  const adminDb = testEnvironment.authenticatedContext('doctor').firestore();
  await assertSucceeds(
    updateDoc(doc(adminDb, `${clinicPath}/appointments/review`), {
      status: 'confirmed',
      updatedAt: serverTimestamp(),
    }),
  );
  await assertFails(
    updateDoc(doc(adminDb, `${clinicPath}/appointments/review`), {
      patientUid: 'changed-owner',
      status: 'confirmed',
      updatedAt: serverTimestamp(),
    }),
  );
});

test('users can create their own basic profile but cannot self-assign extra roles', async () => {
  const db = testEnvironment.authenticatedContext('patient').firestore();
  await assertSucceeds(
    setDoc(doc(db, 'users/patient'), {
      email: 'patient@example.com',
      displayName: 'Clinic patient',
      createdAt: serverTimestamp(),
    }),
  );
  await assertFails(
    setDoc(doc(db, 'users/attacker'), {
      email: 'patient@example.com',
      displayName: 'Clinic patient',
      role: 'admin',
      createdAt: serverTimestamp(),
    }),
  );
  await assertSucceeds(getDoc(doc(db, 'users/patient')));
  await assertFails(getDoc(doc(db, 'users/attacker')));
});

test('users can manage only their own favorite service documents', async () => {
  const patient = testEnvironment.authenticatedContext('patient').firestore();
  const stranger = testEnvironment.authenticatedContext('stranger').firestore();
  const favoritePath = 'users/patient/favorites/checkup';

  await assertSucceeds(
    setDoc(doc(patient, favoritePath), {
      serviceId: 'checkup',
      createdAt: serverTimestamp(),
    }),
  );
  await assertSucceeds(getDocs(collection(patient, 'users/patient/favorites')));
  await assertFails(getDocs(collection(stranger, 'users/patient/favorites')));
  await assertFails(
    setDoc(doc(stranger, 'users/patient/favorites/other'), {
      serviceId: 'other',
      createdAt: serverTimestamp(),
    }),
  );
  await assertFails(
    updateDoc(doc(patient, favoritePath), { serviceId: 'other' }),
  );
  await assertSucceeds(deleteDoc(doc(patient, favoritePath)));
});
