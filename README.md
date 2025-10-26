# Account Abstraction Smart Contracts

A comprehensive implementation of Account Abstraction (ERC-4337) smart contracts for both Ethereum and zkSync Era, enabling gasless transactions, custom validation logic, and enhanced user experiences in Web3 applications.

## 🎯 Business Case & Purpose

### Why Account Abstraction?

Traditional Ethereum accounts (EOAs) have significant limitations:

- **Poor UX**: Users must manage private keys and pay gas fees in ETH
- **Limited Functionality**: No custom validation logic or recovery mechanisms
- **Security Risks**: Loss of private key means permanent loss of funds
- **Adoption Barriers**: Complex wallet management prevents mainstream adoption

### Our Solution

This project implements **Account Abstraction (ERC-4337)** to solve these problems:

- **🚀 Gasless Transactions**: Enable sponsored transactions via paymasters
- **🔐 Custom Authentication**: Support for multi-sig, social recovery, biometric auth
- **💰 Flexible Fee Payment**: Pay gas fees in any ERC-20 token
- **🛡️ Enhanced Security**: Implement custom security policies and spending limits
- **📱 Better UX**: Web2-like user experience with programmable wallets

### Target Use Cases

1. **DeFi Protocols**: Simplify user onboarding with gasless interactions
2. **Gaming Applications**: Enable seamless in-game transactions
3. **Enterprise Solutions**: Implement approval workflows and spending controls
4. **Social Applications**: Support social recovery and shared accounts
5. **Mobile Wallets**: Reduce friction for mobile-first Web3 experiences

## 🏗️ Architecture Overview

```
┌─────────────────┐    ┌──────────────────┐    ┌─────────────────┐
│   User/DApp     │    │   Bundler        │    │   EntryPoint    │
│                 │    │                  │    │                 │
│ Creates UserOp  │───▶│ Bundles & Sends  │───▶│ Validates &     │
│                 │    │ to Mempool       │    │ Executes        │
└─────────────────┘    └──────────────────┘    └─────────────────┘
                                                        │
                                                        ▼
┌─────────────────┐    ┌──────────────────┐    ┌─────────────────┐
│   Paymaster     │    │   Factory        │    │ Smart Account   │
│                 │    │                  │    │                 │
│ Sponsors Gas    │    │ Deploys New      │    │ Custom Logic &  │
│ (Optional)      │    │ Accounts         │    │ Asset Storage   │
└─────────────────┘    └──────────────────┘    └─────────────────┘
```

## 🛠️ Technologies Used

### Core Technologies

- **Solidity 0.8.24**: Smart contract development language
- **Foundry**: Modern Ethereum development framework
- **OpenZeppelin**: Secure, audited smart contract libraries

### Account Abstraction Standards

- **ERC-4337**: Ethereum Account Abstraction standard
- **zkSync Era**: Native account abstraction on Layer 2

### Development Tools

- **Forge**: Fast Solidity testing framework
- **Cast**: Command-line tool for Ethereum interactions
- **Anvil**: Local Ethereum node for development
- **Git Submodules**: Dependency management

### Networks Supported

- **Ethereum Mainnet/Testnets**: Via ERC-4337 implementation
- **zkSync Era**: Native account abstraction support
- **Local Development**: Anvil local blockchain

## 📁 Project Structure

```
account-abstractions/
├── src/
│   ├── ethereum/           # ERC-4337 implementation for Ethereum
│   │   └── MinimalAccount.sol
│   └── zksync/            # Native AA implementation for zkSync Era
│       └── ZKMinimalAccount.sol
├── script/                # Deployment and interaction scripts
│   ├── DeployMinimal.s.sol
│   ├── HelperConfig.s.sol
│   └── SendPackedUserOp.s.sol
├── test/                  # Comprehensive test suite
│   └── ethereum/
│       └── MinimalAccount.t.sol
├── lib/                   # External dependencies
│   ├── account-abstraction/    # Official ERC-4337 contracts
│   ├── foundry-era-contracts/ # zkSync Era system contracts
│   └── openzeppelin-contracts/ # Security & utility libraries
└── foundry.toml          # Foundry configuration
```

## 🚀 Quick Start

### Prerequisites

Ensure you have the following installed:

- [Git](https://git-scm.com/)
- [Foundry](https://book.getfoundry.sh/getting-started/installation)
- [Node.js](https://nodejs.org/) (v16+ recommended)

### Installation

1. **Clone the repository**

   ```bash
   git clone https://github.com/yourusername/account-abstractions.git
   cd account-abstractions
   ```

2. **Install dependencies**

   ```bash
   forge install
   ```

3. **Build the contracts**

   ```bash
   forge build
   ```

4. **Run tests**
   ```bash
   forge test
   ```

### Environment Setup

1. **Create environment file**

   ```bash
   cp .env.example .env
   ```

2. **Configure your environment variables**
   ```bash
   # .env
   PRIVATE_KEY=your_private_key_here
   SEPOLIA_RPC_URL=https://sepolia.infura.io/v3/your_key
   ZKSYNC_RPC_URL=https://mainnet.era.zksync.io
   ETHERSCAN_API_KEY=your_etherscan_api_key
   ```

## 📋 Usage Examples

### Deploy a Minimal Account (Ethereum)

```bash
# Deploy to Sepolia testnet
forge script script/DeployMinimal.s.sol --rpc-url $SEPOLIA_RPC_URL --broadcast --verify
```

### Send a UserOperation

```bash
# Send a packed user operation
forge script script/SendPackedUserOp.s.sol --rpc-url $SEPOLIA_RPC_URL --broadcast
```

### Local Development

```bash
# Start local blockchain
anvil

# Deploy locally (in another terminal)
forge script script/DeployMinimal.s.sol --rpc-url http://localhost:8545 --broadcast
```

## 🧪 Testing

Run the comprehensive test suite:

```bash
# Run all tests
forge test

# Run with verbosity
forge test -vvv

# Run specific test file
forge test --match-path test/ethereum/MinimalAccount.t.sol

# Generate coverage report
forge coverage
```

### Test Coverage Areas

- ✅ Account deployment and initialization
- ✅ UserOperation validation and execution
- ✅ Signature verification (ECDSA)
- ✅ Access control and ownership
- ✅ Gas payment and sponsorship
- ✅ Edge cases and error handling

## 🌐 Deployment

### Ethereum Networks

The project supports deployment to:

- **Mainnet**: Production deployment
- **Sepolia**: Primary testnet
- **Goerli**: Legacy testnet (deprecated)
- **Local**: Anvil development environment

### zkSync Era

Deploy to zkSync Era using the native account abstraction:

```bash
# Configure zkSync environment
export ZKSYNC_PRIVATE_KEY=your_private_key
export ZKSYNC_RPC_URL=https://mainnet.era.zksync.io

# Deploy ZK minimal account
# (Custom deployment script needed for zkSync Era)
```

## 🔧 Configuration

### Foundry Configuration (`foundry.toml`)

```toml
[profile.default]
src = "src"
out = "out"
libs = ["lib"]
remappings = ["@openzeppelin/contracts=lib/openzeppelin-contracts/contracts"]
is-system = true
via-ir = true
optimizer = true
```

### Network Configuration

The `HelperConfig.s.sol` script automatically configures:

- EntryPoint addresses for different networks
- Account factory addresses
- Default account settings

## 🤝 Contributing

We welcome contributions! Please follow these steps:

1. **Fork the repository**
2. **Create a feature branch**
   ```bash
   git checkout -b feature/amazing-feature
   ```
3. **Make your changes**
4. **Add tests** for new functionality
5. **Ensure tests pass**
   ```bash
   forge test
   ```
6. **Commit your changes**
   ```bash
   git commit -m "Add amazing feature"
   ```
7. **Push to your branch**
   ```bash
   git push origin feature/amazing-feature
   ```
8. **Open a Pull Request**

### Development Guidelines

- Follow Solidity style guide and best practices
- Add comprehensive tests for new features
- Update documentation for API changes
- Use meaningful commit messages
- Ensure code passes all linting and formatting checks

## 📚 Resources & Documentation

### Account Abstraction

- [ERC-4337 Specification](https://eips.ethereum.org/EIPS/eip-4337)
- [Account Abstraction Documentation](https://docs.alchemy.com/aa/)
- [Stackup AA Guide](https://docs.stackup.sh/)

### zkSync Era

- [zkSync Era Documentation](https://era.zksync.io/docs/)
- [Native Account Abstraction](https://era.zksync.io/docs/reference/concepts/account-abstraction.html)

### Development Tools

- [Foundry Book](https://book.getfoundry.sh/)
- [OpenZeppelin Contracts](https://docs.openzeppelin.com/contracts/)
- [Solidity Documentation](https://docs.soliditylang.org/)

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🆘 Support & Community

- **Issues**: [GitHub Issues](https://github.com/yourusername/account-abstractions/issues)
- **Discussions**: [GitHub Discussions](https://github.com/yourusername/account-abstractions/discussions)
- **Documentation**: [Project Wiki](https://github.com/yourusername/account-abstractions/wiki)

## 🔮 Roadmap

- [ ] **v1.1**: Paymaster implementation for gasless transactions
- [ ] **v1.2**: Multi-signature account factory
- [ ] **v1.3**: Social recovery mechanisms
- [ ] **v1.4**: Token-based fee payment
- [ ] **v2.0**: Cross-chain account abstraction
- [ ] **v2.1**: Integration with popular DeFi protocols

---

**Built with ❤️ for the Ethereum ecosystem**
