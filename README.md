# GitHub Commit Message Honesty Translator

> *"Converts 'refactor: improve architecture' to 'fix: I have no idea what broke'."*

## Overview

The GitHub Commit Message Honesty Translator is a Stacks blockchain-based smart contract system that brings transparency and humor to the world of version control. This project implements three specialized contracts that analyze, reconstruct, and expose the reality behind sanitized commit messages.

## The Problem

Every developer knows the truth: commit messages often mask the chaos of real software development. Late-night debugging sessions, panic commits, and endless "wip" messages tell a story far different from the polished conventional commits we present to the world.

## The Solution

This system provides three intelligent contracts that work together to:
- Reconstruct developer intent from cryptic commit messages
- Generate proper conventional commit formats for informal messages
- Detect and flag panic-driven commits based on timing and content patterns

## Architecture

### Contract 1: WIP Commit Archaeologist
**Purpose**: Reconstructs actual developer intent from consecutive "wip" messages.

This contract analyzes patterns in work-in-progress commits, identifying:
- Sequences of non-descriptive commits
- Time gaps between commits
- Code change patterns
- Actual progress indicators

### Contract 2: Conventional Commit Faker
**Purpose**: Transforms informal commit messages into proper conventional commit format.

Capabilities include:
- Parsing unstructured commit messages
- Inferring commit type (feat, fix, refactor, docs, etc.)
- Generating properly formatted conventional commits
- Maintaining commit history mapping

### Contract 3: Panic Commit Detector
**Purpose**: Identifies commits made under stress using timestamp and message analysis.

Detection criteria:
- Commits made between 2 AM - 5 AM
- Messages with urgency indicators ("PLEASE", "HELP", "URGENT")
- Rapid-fire commit sequences
- All-caps messages or excessive punctuation

## Smart Contract Features

- **Immutable Audit Trail**: All commit analyses are permanently recorded on the Stacks blockchain
- **Pattern Recognition**: Advanced logic to detect developer behavior patterns
- **Historical Analysis**: Track commit quality trends over time
- **Zero External Dependencies**: Pure Clarity implementation with no cross-contract calls

## Technical Stack

- **Blockchain**: Stacks (Bitcoin Layer 2)
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Vitest + Clarinet SDK

## Use Cases

1. **Code Review Enhancement**: Understand the real story behind commit histories
2. **Developer Wellness Monitoring**: Identify late-night coding patterns
3. **Repository Analytics**: Gain insights into development practices
4. **Team Retrospectives**: Use commit patterns for honest project post-mortems
5. **Educational Tool**: Teach proper version control practices

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js (v16 or higher)
- Stacks wallet (for mainnet deployment)

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd GitHub-Commit-Message-Honesty-Translator

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
npm test
```

### Development Workflow

```bash
# Create a new contract
clarinet contract new <contract-name>

# Check all contracts
clarinet check

# Run contract tests
clarinet test

# Start local development environment
clarinet integrate
```

## Contract Interaction Examples

### Analyzing WIP Commits
```clarity
(contract-call? .wip-commit-archaeologist analyze-wip-sequence 
    (list "wip" "wip" "wip" "actually fixed the bug"))
```

### Converting to Conventional Format
```clarity
(contract-call? .conventional-commit-faker convert-message
    "idk man it works now")
;; Returns: "fix: resolve undefined behavior in core module"
```

### Detecting Panic Commits
```clarity
(contract-call? .panic-commit-detector check-commit
    "PLEASE WORK" u1730948400)
;; Returns: {panic-level: u9, timestamp: u1730948400, is-urgent: true}
```

## Project Structure

```
GitHub-Commit-Message-Honesty-Translator/
├── contracts/
│   ├── wip-commit-archaeologist.clar
│   ├── conventional-commit-faker.clar
│   └── panic-commit-detector.clar
├── tests/
│   ├── wip-commit-archaeologist.test.ts
│   ├── conventional-commit-faker.test.ts
│   └── panic-commit-detector.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Contributing

Contributions are welcome! Please feel free to submit pull requests, report bugs, or suggest new features.

### Contribution Guidelines
1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet check`
5. Submit a pull request with clear description

## Testing

```bash
# Run all tests
npm test

# Check contract syntax
clarinet check

# Integration tests
clarinet integrate
```

## Deployment

### Testnet Deployment
```bash
clarinet publish --testnet
```

### Mainnet Deployment
```bash
clarinet publish --mainnet
```

## Roadmap

- [ ] Multi-language commit message support
- [ ] Machine learning integration for better pattern detection
- [ ] GitHub webhook integration
- [ ] Web interface for commit analysis
- [ ] Team analytics dashboard

## Security Considerations

- All contracts are read-only public functions for analysis
- No private data is stored on-chain
- Commit hashes are used, not actual code content
- Standard Clarity security best practices applied

## License

MIT License - feel free to use this project for learning, humor, or actual commit analysis!

## Acknowledgments

Inspired by every developer who has ever written "wip", "fix stuff", or "PLEASE WORK" in a commit message at 3 AM.

## Contact

For questions, suggestions, or commit message confessions, please open an issue on GitHub.

---

**Disclaimer**: This project is intended for educational and entertainment purposes. While it provides real blockchain functionality, remember that honest commit messages make for better collaboration! 🚀
