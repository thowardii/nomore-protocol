# Contributing to NoMore Protocol

Thank you for your interest in contributing to the NoMore Protocol! This document provides guidelines and information for contributors who want to help build the future of decentralized governance.

## Table of Contents

- [Code of Conduct](#code-of-conduct)
- [Getting Started](#getting-started)
- [Development Setup](#development-setup)
- [Contributing Guidelines](#contributing-guidelines)
- [Pull Request Process](#pull-request-process)
- [Issue Reporting](#issue-reporting)
- [Security Vulnerabilities](#security-vulnerabilities)
- [Community](#community)

## Code of Conduct

The NoMore Protocol is committed to fostering an open and welcoming environment. We expect all contributors to adhere to our Code of Conduct, which emphasizes:

- **Respect**: Treat all community members with respect and kindness
- **Inclusivity**: Welcome contributors from all backgrounds and experience levels
- **Collaboration**: Work together constructively to improve the platform
- **Transparency**: Communicate openly and honestly about ideas and concerns
- **Accountability**: Take responsibility for your actions and their impact on the community

## Getting Started

### Prerequisites

Before contributing, ensure you have the following installed:

- **Node.js** (v18 or higher)
- **npm** or **yarn**
- **Git**
- **MetaMask** or compatible Web3 wallet
- **Code editor** (VS Code recommended)

### Understanding the Project

The NoMore Protocol consists of three main components:

1. **Smart Contracts** (`/contracts`): Solidity contracts for on-chain governance
2. **Frontend** (`/frontend`): React-based user interface
3. **Backend** (`/backend`): Node.js API and off-chain services

## Development Setup

### 1. Fork and Clone

```bash
# Fork the repository on GitHub, then clone your fork
git clone https://github.com/YOUR_USERNAME/nomore-protocol.git
cd nomore-protocol

# Add the original repository as upstream
git remote add upstream https://github.com/original-owner/nomore-protocol.git
```

### 2. Install Dependencies

```bash
# Install all dependencies for all components
npm run install:all

# Or install individually
npm install                                    # Root dependencies
cd frontend/nomore-frontend && npm install    # Frontend dependencies
cd ../../backend && npm install               # Backend dependencies
```

### 3. Environment Setup

```bash
# Copy environment template
cp .env.example .env

# Edit .env with your configuration
# Add your Ethereum RPC URLs, private keys, etc.
```

### 4. Start Development Environment

```bash
# Start all services
npm run dev

# Or start individually
npm run dev:frontend    # Frontend only
npm run dev:backend     # Backend only
```

## Contributing Guidelines

### Branch Naming

Use descriptive branch names that indicate the type of work:

- `feature/petition-search` - New features
- `fix/voting-bug` - Bug fixes
- `docs/api-reference` - Documentation updates
- `refactor/contract-optimization` - Code refactoring
- `test/integration-tests` - Test additions

### Commit Messages

Follow conventional commit format:

```
type(scope): description

[optional body]

[optional footer]
```

**Types:**
- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation changes
- `style`: Code style changes (formatting, etc.)
- `refactor`: Code refactoring
- `test`: Adding or updating tests
- `chore`: Maintenance tasks

**Examples:**
```
feat(voting): add quadratic voting mechanism
fix(petition): resolve signature validation issue
docs(readme): update installation instructions
```

### Code Style

#### Smart Contracts
- Follow [Solidity Style Guide](https://docs.soliditylang.org/en/latest/style-guide.html)
- Use NatSpec comments for all public functions
- Include comprehensive tests for all contract functionality
- Ensure gas optimization where possible

#### Frontend
- Use ESLint and Prettier for code formatting
- Follow React best practices and hooks patterns
- Implement responsive design principles
- Include accessibility features (ARIA labels, keyboard navigation)

#### Backend
- Follow Node.js best practices
- Use async/await for asynchronous operations
- Implement proper error handling and logging
- Include input validation and sanitization

### Testing Requirements

All contributions must include appropriate tests:

#### Smart Contract Tests
```bash
# Run contract tests
npm run test:contracts

# Test specific contract
cd contracts && npx hardhat test test/Petition.test.js
```

#### Frontend Tests
```bash
# Run frontend tests
npm run test:frontend

# Run with coverage
cd frontend/nomore-frontend && npm run test:coverage
```

#### Backend Tests
```bash
# Run backend tests
npm run test:backend

# Run integration tests
cd backend && npm run test:integration
```

### Documentation

- Update relevant documentation for any new features
- Include inline code comments for complex logic
- Update API documentation for backend changes
- Add examples and usage instructions

## Pull Request Process

### 1. Prepare Your Changes

```bash
# Ensure your branch is up to date
git checkout main
git pull upstream main
git checkout your-feature-branch
git rebase main
```

### 2. Run Quality Checks

```bash
# Run all tests
npm test

# Check code formatting
npm run lint

# Run security audit
npm run audit
```

### 3. Create Pull Request

1. **Title**: Use a clear, descriptive title
2. **Description**: Include:
   - What changes were made and why
   - Any breaking changes
   - Screenshots for UI changes
   - Testing instructions
3. **Checklist**: Ensure all items are completed:
   - [ ] Tests pass
   - [ ] Code follows style guidelines
   - [ ] Documentation updated
   - [ ] No security vulnerabilities introduced

### 4. Review Process

- All PRs require at least one review from a maintainer
- Address feedback promptly and professionally
- Keep discussions focused on the code and technical aspects
- Be open to suggestions and alternative approaches

## Issue Reporting

### Bug Reports

When reporting bugs, include:

1. **Environment**: OS, browser, Node.js version, etc.
2. **Steps to Reproduce**: Clear, numbered steps
3. **Expected Behavior**: What should happen
4. **Actual Behavior**: What actually happens
5. **Screenshots/Logs**: If applicable
6. **Additional Context**: Any other relevant information

### Feature Requests

For new features, provide:

1. **Problem Statement**: What problem does this solve?
2. **Proposed Solution**: How should it work?
3. **Alternatives Considered**: Other approaches you've thought about
4. **Use Cases**: Who would benefit and how?
5. **Implementation Ideas**: Technical approach (if you have thoughts)

### Issue Labels

We use labels to categorize issues:

- `bug`: Something isn't working
- `enhancement`: New feature or improvement
- `documentation`: Documentation needs
- `good first issue`: Good for newcomers
- `help wanted`: Extra attention needed
- `security`: Security-related issues
- `frontend`: Frontend-specific issues
- `backend`: Backend-specific issues
- `contracts`: Smart contract issues

## Security Vulnerabilities

**DO NOT** create public issues for security vulnerabilities.

Instead:
1. Email security@nomore-protocol.org
2. Include detailed description of the vulnerability
3. Provide steps to reproduce (if applicable)
4. Allow time for the team to address the issue before public disclosure

We follow responsible disclosure practices and will acknowledge your contribution.

## Community

### Communication Channels

- **Discord**: [Join our community](https://discord.gg/nomore-protocol)
- **Forum**: [Community discussions](https://forum.nomore-protocol.org)
- **Twitter**: [@NoMoreProtocol](https://twitter.com/NoMoreProtocol)
- **GitHub Discussions**: For technical discussions

### Getting Help

If you need help:

1. Check existing documentation and issues
2. Ask in Discord or GitHub Discussions
3. Create a new issue with the `help wanted` label

### Recognition

Contributors are recognized in:
- Project README
- Release notes
- Community highlights
- Annual contributor reports

## Development Workflow

### Typical Contribution Flow

1. **Identify** an issue or feature to work on
2. **Discuss** your approach (for larger changes)
3. **Fork** and create a feature branch
4. **Develop** your changes with tests
5. **Test** thoroughly in your local environment
6. **Submit** a pull request
7. **Collaborate** during the review process
8. **Celebrate** when your contribution is merged!

### Release Process

- We follow semantic versioning (SemVer)
- Releases are tagged and include detailed changelogs
- Breaking changes are clearly documented
- Migration guides provided for major updates

## Resources

### Learning Resources

- [Ethereum Development Documentation](https://ethereum.org/developers/)
- [Solidity Documentation](https://docs.soliditylang.org/)
- [React Documentation](https://reactjs.org/docs/)
- [Web3 Development Guide](https://web3.guide/)

### Tools and Libraries

- **Hardhat**: Ethereum development environment
- **OpenZeppelin**: Secure smart contract library
- **React**: Frontend framework
- **Tailwind CSS**: Utility-first CSS framework
- **Ethers.js**: Ethereum library

Thank you for contributing to the NoMore Protocol! Together, we're building the future of decentralized governance.
