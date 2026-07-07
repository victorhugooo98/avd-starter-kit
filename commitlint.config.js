module.exports = {
  extends: ['@commitlint/config-conventional'],
  rules: {
    'type-enum': [2, 'always', [
      'feat',     // New feature
      'fix',      // Bug fix
      'docs',     // Documentation only
      'style',    // Code style (formatting, semicolons)
      'refactor', // Code refactor
      'perf',     // Performance improvement
      'test',     // Adding tests
      'chore',    // Build process, dependencies
      'revert',   // Revert previous commit
      'wip',      // Work in progress
    ]],
    'subject-case': [0], // Allow any case for subject
    'header-max-length': [2, 'always', 100],
  },
};
