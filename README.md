# Mental Wellness Companion

A blockchain-based mental health support system built on the Stacks blockchain using Clarity smart contracts. This decentralized application helps users maintain their mental well-being through mood tracking, pattern analysis, and personalized meditation guidance.

## Overview

Mental Wellness Companion leverages blockchain technology to provide users with secure, private, and verifiable mental health support tools. The system consists of two core smart contracts that work together to deliver a comprehensive wellness experience.

## Features

### 🌈 Mood Tracking
- **Daily Mood Logging**: Record your emotional state throughout the day
- **Pattern Recognition**: Analyze mood trends over time to identify triggers and patterns
- **Historical Analysis**: Access your complete mood history stored securely on-chain
- **Trigger Identification**: Log and track specific events or situations that affect your mood
- **Privacy-First**: Your data is stored on the blockchain with cryptographic security

### 🧘 Guided Meditation
- **Personalized Sessions**: Receive meditation recommendations based on your current emotional state
- **Session Tracking**: Keep a record of completed meditation practices
- **Progress Monitoring**: Track your meditation journey and consistency
- **Emotional State Adaptation**: Meditation content tailored to your specific needs
- **Duration Flexibility**: Choose sessions that fit your schedule

## Smart Contracts

### mood-tracker
Manages the logging and analysis of daily mood patterns and triggers. This contract enables users to:
- Log daily mood entries with timestamps
- Record emotional intensity and contextual triggers
- Retrieve historical mood data
- Generate insights from mood patterns
- Maintain privacy while ensuring data integrity

### meditation-guide
Provides guided meditation sessions tailored to the user's current emotional state. This contract offers:
- Meditation session recommendations
- Customized content based on mood analysis
- Session completion tracking
- Practice history and statistics
- Adaptive guidance system

## Technical Architecture

### Built With
- **Clarity**: Smart contract language for Stacks blockchain
- **Clarinet**: Development environment and testing framework
- **Stacks Blockchain**: Layer-1 blockchain that settles on Bitcoin

### Contract Design Principles
- **Privacy**: User data is controlled by wallet addresses
- **Simplicity**: Clean, readable code without unnecessary complexity
- **Security**: No cross-contract calls to minimize attack vectors
- **Efficiency**: Optimized for minimal computation costs
- **Transparency**: All logic is auditable on-chain

## Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Stacks wallet for blockchain interaction
- Basic understanding of Clarity smart contracts

### Installation

```bash
# Clone the repository
git clone https://github.com/aishamohammed5321-eng/Mental-Wellness-Companion.git

# Navigate to project directory
cd Mental-Wellness-Companion

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

### Usage

#### Logging a Mood Entry
```clarity
(contract-call? .mood-tracker log-mood u5 "feeling anxious about work presentation")
```

#### Retrieving Mood History
```clarity
(contract-call? .mood-tracker get-mood-history tx-sender u10)
```

#### Getting Meditation Recommendation
```clarity
(contract-call? .meditation-guide get-session-recommendation u3)
```

#### Recording Meditation Session
```clarity
(contract-call? .meditation-guide complete-session u15 "deep breathing exercise")
```

## Development

### Project Structure
```
Mental-Wellness-Companion/
├── contracts/
│   ├── mood-tracker.clar
│   └── meditation-guide.clar
├── tests/
│   ├── mood-tracker_test.ts
│   └── meditation-guide_test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

### Running Tests
```bash
# Run all tests
clarinet test

# Check contract syntax
clarinet check

# Start local development environment
clarinet integrate
```

## Roadmap

- [ ] Enhanced analytics with data visualization
- [ ] Integration with wearable devices for biometric data
- [ ] Community support features
- [ ] Mental health professional consultation system
- [ ] Multi-language support for global accessibility
- [ ] Mobile application interface
- [ ] AI-powered insights and recommendations

## Contributing

We welcome contributions to improve Mental Wellness Companion! Please feel free to submit issues, fork the repository, and create pull requests.

### Contribution Guidelines
1. Fork the project
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## Privacy & Ethics

Mental wellness data is highly sensitive. This project is designed with privacy as a core principle:
- All data is controlled by the user's wallet
- No centralized storage of personal information
- Transparent smart contract logic
- User sovereignty over their data

**Disclaimer**: This tool is designed to support mental wellness practices but is not a replacement for professional mental health care. If you're experiencing mental health challenges, please consult with a qualified healthcare provider.

## License

This project is open source and available under the MIT License.

## Support

For questions, issues, or suggestions:
- Open an issue on GitHub
- Contact the development team
- Join our community discussions

## Acknowledgments

- Stacks Foundation for blockchain infrastructure
- Hiro Systems for Clarity development tools
- Mental health professionals who provided guidance
- The open-source community for continuous support

---

**Built with ❤️ for mental wellness on the Stacks blockchain**
