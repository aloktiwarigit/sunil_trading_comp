/** @type {import('jest').Config} */
module.exports = {
  testEnvironment: 'node',
  rootDir: '.',
  roots: ['<rootDir>/src'],
  moduleDirectories: ['node_modules', '<rootDir>/node_modules'],
  modulePaths: ['<rootDir>/node_modules'],
  moduleNameMapper: {
    '^@firebase/rules-unit-testing$':
      '<rootDir>/node_modules/@firebase/rules-unit-testing/dist/index.cjs.js',
    '^firebase/firestore$':
      '<rootDir>/node_modules/firebase/firestore/dist/index.cjs.js',
    '^firebase/compat/app$':
      '<rootDir>/node_modules/firebase/compat/app/dist/index.cjs.js',
    '^firebase/compat/storage$':
      '<rootDir>/node_modules/firebase/compat/storage/dist/index.cjs.js',
  },
  transform: {
    '^.+\\.tsx?$': '<rootDir>/node_modules/ts-jest/dist/index.js',
  },
  testMatch: ['<rootDir>/src/**/*.test.ts', '<rootDir>/src/**/*.spec.ts'],
  testTimeout: 30000,
  verbose: true,
  // Run test files sequentially so both can share the single Firestore
  // emulator without clearFirestore() in one file racing against seeding
  // in another. Both cross_tenant_integrity.test.ts (Firestore) and
  // cross_tenant_storage.test.ts (Storage, also seeds Firestore for
  // shopIsWritable lookups) call clearFirestore() in beforeEach.
  maxWorkers: 1,
};
