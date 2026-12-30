# Contributing to NAVYA-RFID

Thank you for your interest in contributing to NAVYA-RFID! This document provides guidelines and instructions for contributing.

## Code of Conduct

- Be respectful and inclusive
- Use welcoming and inclusive language
- Focus on what is best for the community
- Show empathy towards others

## Getting Started

1. **Fork the repository** on GitHub
2. **Clone your fork** locally:
   ```bash
   git clone https://github.com/your-username/NAVYA-RFID.git
   cd NAVYA-RFID
   ```
3. **Create a branch** for your feature:
   ```bash
   git checkout -b feature/your-feature-name
   ```

## Development Setup

1. Install dependencies:
   ```bash
   make install
   ```

2. Set up environment files:
   ```bash
   make setup-env
   ```

3. Start development services:
   ```bash
   make up
   ```

## Making Changes

### Python Code Style

- Follow PEP 8
- Use type hints
- Maximum line length: 100 characters
- Format with `black`:
  ```bash
  cd backend
  black app
  ```

### JavaScript/React Code Style

- Use ESLint and Prettier
- Format with:
  ```bash
  cd frontend
  npx prettier --write src
  ```

### Commit Messages

- Use clear, descriptive messages
- Start with a verb (Add, Fix, Update, Remove, etc.)
- Keep commits atomic and logical

Examples:
```
Add RFID tag validation
Fix JWT token expiration bug
Update API documentation
```

## Testing

Before submitting a PR:

1. **Run all tests**:
   ```bash
   make test
   ```

2. **Backend tests**:
   ```bash
   make test-backend
   ```

3. **Frontend tests**:
   ```bash
   make test-frontend
   ```

4. **Lint code**:
   ```bash
   make lint
   ```

## Documentation

- Update README.md if adding features
- Add docstrings to new functions
- Update API_GUIDE.md for new endpoints
- Include comments for complex logic

## Submitting Changes

1. **Push to your fork**:
   ```bash
   git push origin feature/your-feature-name
   ```

2. **Create a Pull Request** on GitHub with:
   - Clear title describing the change
   - Detailed description of what and why
   - Reference related issues (e.g., "Fixes #123")
   - Screenshot if UI changes

3. **Wait for review** and address feedback

## Pull Request Guidelines

- Keep PRs focused on a single feature/fix
- Ensure all tests pass
- Add tests for new functionality
- Update documentation as needed
- Follow the existing code style

## Running Tests Locally

### Backend

```bash
cd backend
python -m pytest tests/ -v
```

### Frontend

```bash
cd frontend
npm test -- --watch
```

## Database Changes

If your changes affect the database schema:

1. Update `database/schema.sql`
2. Run migrations:
   ```bash
   make db-reset
   ```

## Adding Dependencies

### Backend

```bash
cd backend
pip install package-name
pip freeze > requirements.txt
```

### Frontend

```bash
cd frontend
npm install package-name
```

Then commit both the updated requirements file and package files.

## Performance Considerations

- Profile code for bottlenecks
- Avoid unnecessary database queries (use pagination)
- Implement caching where appropriate
- Consider API rate limiting

## Security

- Never commit secrets or API keys
- Validate and sanitize user input
- Use parameterized queries
- Follow OWASP guidelines
- Report security issues privately

## Common Tasks

### Running backend locally

```bash
cd backend
python main.py
```

### Running frontend locally

```bash
cd frontend
npm start
```

### Accessing database

```bash
make shell-db
```

### Viewing logs

```bash
make logs
```

## Issues and Bug Reports

When reporting issues:

1. **Check existing issues** first
2. **Use a clear title** describing the problem
3. **Include steps to reproduce**
4. **Add environment details** (OS, Python version, etc.)
5. **Attach logs** if relevant

Template:
```
**Describe the bug**
A clear description of what the bug is.

**Steps to reproduce**
1. ...
2. ...

**Expected behavior**
What should happen

**Actual behavior**
What actually happens

**Environment**
- OS: 
- Python version:
- Docker version (if applicable):
```

## Feature Requests

Include:
- Clear description of the feature
- Use cases and examples
- Potential implementation approach
- Any concerns or considerations

## Review Process

- At least one approval required before merge
- CI/CD checks must pass
- Code review focuses on:
  - Code quality and style
  - Test coverage
  - Security
  - Performance
  - Documentation

## Questions?

- Check existing documentation
- Search closed issues and discussions
- Open a discussion or issue

Thank you for contributing!
