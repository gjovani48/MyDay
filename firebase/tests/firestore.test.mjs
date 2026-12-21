import { after, before, beforeEach, describe, test } from 'node:test';
import { assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import { Timestamp, deleteDoc, doc, getDoc, serverTimestamp, setDoc } from 'firebase/firestore';
import { testEnvironment } from './helpers.mjs';

let env;
before(async () => (env = await testEnvironment()));
after(() => env.cleanup());
beforeEach(() => env.clearFirestore());

const ana = () => env.authenticatedContext('ana').firestore();
const ben = () => env.authenticatedContext('ben').firestore();
const nobody = () => env.unauthenticatedContext().firestore();

const page = (fields = {}) => ({
  id: 'page-1',
  entryDate: '2026-12-20',
  title: 'Sunday',
  mood: 4,
  templateId: 'golden-hour',
  style: { font: 'Caveat', fontSize: 22 },
  coverPhotoId: 'photo-1',
  blocks: [{ type: 'paragraph', id: 'p', text: 'We walked to the sea.' }],
  createdAt: Timestamp.fromDate(new Date('2026-12-20T09:00:00Z')),
  updatedAt: Timestamp.fromDate(new Date('2026-12-20T10:00:00Z')),
  deletedAt: null,
  serverUpdatedAt: serverTimestamp(),
  ...fields,
});

const photo = (fields = {}) => ({
  id: 'photo-1',
  entryId: 'page-1',
  cloudPath: 'users/ana/photos/photo-1.jpg',
  width: 2048,
  height: 1536,
  caption: 'The sea',
  altText: '',
  uploadedAt: null,
  ...fields,
});

/** Puts a document in place without the rules. */
const seed = (path, data) =>
  env.withSecurityRulesDisabled((ctx) => setDoc(doc(ctx.firestore(), path), data));

describe('your own folder', () => {
  test('you can write, read and delete your pages', async () => {
    const ref = doc(ana(), 'users/ana/entries/page-1');
    await assertSucceeds(setDoc(ref, page()));
    await assertSucceeds(getDoc(ref));
    await assertSucceeds(setDoc(ref, page({ title: 'Edited', deletedAt: Timestamp.now() })));
    await assertSucceeds(deleteDoc(ref));
  });

  test('you can write your profile and photo details', async () => {
    await assertSucceeds(
      setDoc(doc(ana(), 'users/ana'), {
        displayName: 'Ana',
        photoUrl: null,
        provider: 'apple.com',
        lastBackupAt: Timestamp.now(),
      }),
    );
    await assertSucceeds(setDoc(doc(ana(), 'users/ana/photos/photo-1'), photo()));
    await assertSucceeds(deleteDoc(doc(ana(), 'users/ana')));
  });

  test('a page with only the required fields is fine', async () => {
    const { title, mood, templateId, coverPhotoId, deletedAt, ...required } = page();
    await assertSucceeds(setDoc(doc(ana(), 'users/ana/entries/page-1'), required));
  });
});

describe("someone else's folder", () => {
  beforeEach(async () => {
    await seed('users/ana', { displayName: 'Ana', provider: 'google.com' });
    await seed('users/ana/entries/page-1', page({ serverUpdatedAt: Timestamp.now() }));
    await seed('users/ana/photos/photo-1', photo());
  });

  for (const [who, db] of [
    ['another user', ben],
    ['someone signed out', nobody],
  ]) {
    test(`${who} can't read, change or delete anything`, async () => {
      for (const path of ['users/ana', 'users/ana/entries/page-1', 'users/ana/photos/photo-1']) {
        await assertFails(getDoc(doc(db(), path)));
        await assertFails(deleteDoc(doc(db(), path)));
      }
      await assertFails(setDoc(doc(db(), 'users/ana/entries/page-2'), page({ id: 'page-2' })));
      await assertFails(setDoc(doc(db(), 'users/ana/photos/photo-1'), photo()));
    });
  }

  test('nothing outside users/{uid} is open', async () => {
    await assertFails(setDoc(doc(ana(), 'shared/notes'), { text: 'hi' }));
    await assertFails(getDoc(doc(ana(), 'shared/notes')));
    await assertFails(setDoc(doc(ana(), 'users/ana/other/x'), { text: 'hi' }));
  });
});

describe('bad pages are refused', () => {
  const cases = {
    'an id that differs from the document': page({ id: 'page-2' }),
    'a date in the wrong format': page({ entryDate: '20 Dec 2026' }),
    'a mood of 6': page({ mood: 6 }),
    'a mood of 2.5': page({ mood: 2.5 }),
    'blocks that are not a list': page({ blocks: 'hello' }),
    'a style that is not a map': page({ style: 'Caveat' }),
    'times as text': page({ updatedAt: '2026-12-20T10:00:00Z' }),
    'a made-up server time': page({ serverUpdatedAt: Timestamp.fromDate(new Date('2030-01-01')) }),
    'an unknown field': page({ secret: true }),
    'a missing style': (({ style, ...rest }) => rest)(page()),
  };
  for (const [name, data] of Object.entries(cases)) {
    test(name, () => assertFails(setDoc(doc(ana(), 'users/ana/entries/page-1'), data)));
  }

  test('a photo pointing at someone else\'s file', () =>
    assertFails(
      setDoc(
        doc(ana(), 'users/ana/photos/photo-1'),
        photo({ cloudPath: 'users/ben/photos/photo-1.jpg' }),
      ),
    ));

  test('a photo with no size', () =>
    assertFails(setDoc(doc(ana(), 'users/ana/photos/photo-1'), photo({ width: 0 }))));

  test('a profile with an unknown sign-in provider', () =>
    assertFails(setDoc(doc(ana(), 'users/ana'), { provider: 'myspace.com' })));
});
