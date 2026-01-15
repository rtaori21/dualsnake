# Project Development Rules

The following rules are mandatory and must be followed for all contributions to Snake Duel.

## 1. File Structure & Documentation

### Python/Dart Files
- Every file must start with:
  - Module-level docstring explaining the purpose of the file, how it is used, and its relation to other files
  - Change Log section at the top with:
    - Date of change
    - Developer/AI agent name
    - Summary of the change
- Every function and class must have docstrings describing purpose, parameters, return values, and exceptions

### Documentation Files
- `README.md`: High-level project description, setup, run, test
- `RULES.md`: All development rules, testing guidelines, deployment process
- `CHANGELOG.md`: Version history with all changes
- `docs/` folder for detailed docs (features, architecture, workflows)
- After each feature, add a file under `docs/features/`:
  - What the feature does
  - Files changed
  - How to use it

## 2. Branching & Git Workflow

### Branch Naming
- `feature/<short-description>` for new features
- `bugfix/<short-description>` for fixes
- `docs/<short-description>` for documentation-only changes
- `hotfix/<short-description>` for urgent production fixes

### Commit Messages
Use conventional commits: `type(scope): short description`
- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation only
- `style`: Code formatting (no logic change)
- `refactor`: Code restructuring (no feature change)
- `test`: Adding/modifying tests
- `chore`: Build, dependencies, tooling

Examples:
```
feat(game): add ice fruit power-up
fix(snake): correct wrap-around at boundaries
docs(readme): update setup instructions
refactor(provider): simplify game state management
```

### Pull Requests
- No direct commits to `main` — always use Pull Requests (PRs)
- PRs must:
  - Pass all tests
  - Be reviewed (human or AI)
  - Include updated documentation
  - Have a clear description of changes

## 3. Feature Development Rules

### Planning
- Before coding, discuss the plan
- Create a feature proposal (brief): Goal, Steps, Expected file changes
- Get approval before major changes

### Coding Standards
- Follow Flutter/Dart best practices
- Use type hints everywhere
- Avoid hardcoding values; use configuration files (`constants.dart`, `.env`)
- Keep functions small and focused (< 50 lines preferred)
- Use meaningful variable and function names

### Never
- Use dummy data without approval
- Skip testing
- Start without a plan
- Push directly to main
- Leave TODO comments without creating issues

### Always
- Follow existing code style and patterns
- Add docstrings to all public APIs
- Update CHANGELOG for user-facing changes
- Test on multiple screen sizes

## 4. Testing Rules

### Test Structure
```
tests/
├── unit/           # Unit tests for models and logic
├── widget/         # Widget tests for UI components
└── integration/    # Integration tests for full flows
```

### Requirements
- Each feature must include unit tests
- Widget tests for new UI components
- Integration tests for critical user flows
- Tests must pass before merging
- Target coverage: ≥ 80%

### Running Tests
```bash
flutter test                    # Run all tests
flutter test --coverage         # With coverage report
flutter test test/unit/         # Run specific folder
```

## 5. Code Quality & Review

### Tools
- `dart analyze` for static analysis
- `dart format` for code formatting
- Follow Flutter lints (`flutter_lints` package)

### Review Checklist
- [ ] Readable and minimal complexity
- [ ] Follows architecture guidelines
- [ ] No unused imports or dead code
- [ ] Security considerations addressed
- [ ] Performance impact evaluated
- [ ] Documentation updated
- [ ] Tests included

## 6. Repository Hygiene

### File Management
- Archive unused files under `archive/` instead of deleting
- Remove temporary/debug files before commit
- Keep `.gitignore` updated
- Periodically review repo for cleanup

### Git Hygiene
- Keep commits small and focused
- Squash commits if needed before merging
- Delete merged feature branches
- Use meaningful branch names

## 7. Deployment & Release

### Before Merging to Main
- All tests pass
- Documentation updated
- Feature summary created
- CHANGELOG updated

### Release Process
1. Update version in `pubspec.yaml`
2. Update CHANGELOG with release notes
3. Create git tag: `git tag v1.0.0`
4. Build release artifacts
5. Test release build on device
6. Deploy to stores

### Version Numbering
Follow Semantic Versioning:
- **MAJOR**: Incompatible API changes
- **MINOR**: New features, backward compatible
- **PATCH**: Bug fixes, backward compatible

## 8. AI Agent Compliance

AI Agents contributing to this project must:
- Follow all rules in this document
- Never skip docstrings or tests
- Document changes for every feature in:
  - Code (CHANGE LOG section at top of file)
  - `docs/features/`
- Generate a summary document for every merged PR:
  - Problem description
  - Solution approach
  - Files changed
  - Testing summary

## 9. Flutter-Specific Guidelines

### State Management
- Use Provider for app-wide state
- Keep widgets stateless when possible
- Avoid deeply nested setState calls

### Widget Structure
```dart
/// Description of what this widget does.
class MyWidget extends StatelessWidget {
  /// Parameter description
  final String title;
  
  const MyWidget({super.key, required this.title});
  
  @override
  Widget build(BuildContext context) {
    // Widget implementation
  }
}
```

### Flame Engine
- Keep game logic in providers
- Use components for rendering only
- Handle resize events properly
- Dispose of controllers and subscriptions

## 10. Security Considerations

- Never commit API keys or secrets
- Use environment variables for sensitive config
- Validate user input
- Use secure Firebase rules
- Follow OAuth best practices for sign-in

