# 🧠 Logic Forge

A comprehensive decentralized platform for creating logic systems, rule engines, condition evaluation, and automated decision-making built on the Stacks blockchain using Clarity smart contracts.

## 🌟 Features

- **📋 Logic Systems**: Create and manage complex logic systems with custom rules
- **🔧 Rule Engine**: Define conditional rules with actions and priority ordering
- **⚙️ Condition Evaluation**: Advanced condition processing with custom operators
- **🔄 Variable Management**: Dynamic variables with type safety and constants
- **🔐 Access Control**: Granular permissions for read/execute/modify/admin operations
- **📊 Analytics**: Execution tracking and performance metrics
- **⚡ Automation**: Execute rules automatically based on conditions
- **💰 Economic Model**: Fee-based system creation and rule execution

## 🔧 Smart Contract Overview

The `logic-forge.clar` contract provides:

### Core Functions

#### 🧠 Logic System Management
```clarity
(create-logic-system name description access-type)
(toggle-system-status system-id)
```
Create and manage logic systems with configurable access controls.

#### 📋 Rule Creation & Management
```clarity
(create-rule system-id rule-name condition-expression action-type action-data priority)
(toggle-rule-status rule-id)
```
Define rules with conditions, actions, and priority levels.

#### ⚡ Rule Execution
```clarity
(execute-rule rule-id input-data)
```
Execute rules with input data and automatic condition evaluation.

#### 🔄 Variable Operations
```clarity
(set-variable system-id variable-name value data-type)
```
Manage system variables for dynamic rule evaluation.

#### 🔐 Permission System
```clarity
(grant-system-permission system-id user can-read can-execute can-modify can-admin)
```
Control access to logic systems with fine-grained permissions.

#### ⚙️ Condition Operators
```clarity
(add-condition-operator operator symbol description operand-count)
```
Extend the system with custom logical operators.

### 📊 Read-Only Functions

- `get-logic-system` - Retrieve logic system details and metadata
- `get-rule` - View rule definitions and execution statistics
- `get-rule-execution` - Access execution history and results
- `get-system-permissions` - Check user permissions for systems
- `get-variable` - View variable values and types
- `get-condition-operator` - List available logical operators
- `get-system-analytics` - Performance metrics and usage statistics
- `get-platform-stats` - Platform-wide statistics
- `can-execute-system` - Permission validation utility

### 🔐 Admin Functions

- `update-platform-fees` - Modify system creation and execution fees

## 🎯 Platform Mechanics

### Logic System Lifecycle
```
🧠 System Created → 📋 Rules Added → 🔄 Variables Set → 🔐 Permissions Granted →
  ↓
⚡ Rules Executed → ⚙️ Conditions Evaluated → 🎯 Actions Performed → 📊 Analytics Updated
```

### 📋 Rule Components
- **Conditions**: Logical expressions using variables and operators
- **Actions**: Operations to perform when conditions are met
- **Priority**: Execution order for multiple matching rules
- **Status**: Enable/disable rules dynamically
- **Analytics**: Track execution success and performance

### 💳 Economics
- **System Creation Fee**: 50,000 microSTX per logic system
- **Rule Execution Fee**: 1,000 microSTX per execution
- **Fee Distribution**: All fees go to contract owner
- **Gas Tracking**: Monitor execution costs for optimization

### 🔐 Permission Levels
- **Read**: View system definitions and rule configurations
- **Execute**: Run rules and trigger actions
- **Modify**: Create/edit rules and manage variables
- **Admin**: Full system control including permission management

## 🛠️ Installation & Setup

### Prerequisites
- Node.js (v16+)
- Clarinet CLI
- Stacks Wallet

### Quick Start

1. **Clone the repository**
```bash
git clone https://github.com/your-username/Logic-Forge.git
cd Logic-Forge
```

2. **Install dependencies**
```bash
npm install
```

3. **Check contract syntax**
```bash
clarinet check
```

4. **Run tests**
```bash
npm test
```

5. **Deploy to devnet**
```bash
clarinet integrate
```

## 📈 Usage Examples

### Creating a Logic System
```typescript
// Example: Create an automated trading logic system
const systemName = "Automated Trading Rules";
const description = "Logic system for automated cryptocurrency trading decisions";
const accessType = "private";

await contractCall({
  contractAddress: "ST1234...",
  contractName: "logic-forge",
  functionName: "create-logic-system",
  functionArgs: [systemName, description, accessType],
  postConditionMode: PostConditionMode.Allow
});
```

### Creating Rules
```typescript
// Create a buy rule
const systemId = 0;
const ruleName = "Buy Signal Rule";
const conditionExpression = "price < support_level AND volume > avg_volume";
const actionType = "buy";
const actionData = "amount: 100, price: market, stop_loss: 5%";
const priority = 1;

await contractCall({
  contractAddress: "ST1234...",
  contractName: "logic-forge",
  functionName: "create-rule",
  functionArgs: [systemId, ruleName, conditionExpression, actionType, actionData, priority]
});

// Create a sell rule
await contractCall({
  contractAddress: "ST1234...",
  contractName: "logic-forge",
  functionName: "create-rule",
  functionArgs: [systemId, "Sell Signal Rule", "price > resistance_level AND rsi > 70", "sell", "amount: 50, price: market", 2]
});
```

### Setting Variables
```typescript
// Set trading parameters
await contractCall({
  contractAddress: "ST1234...",
  contractName: "logic-forge",
  functionName: "set-variable",
  functionArgs: [systemId, "support_level", "45000", "number"]
});

await contractCall({
  contractAddress: "ST1234...",
  contractName: "logic-forge",
  functionName: "set-variable",
  functionArgs: [systemId, "resistance_level", "50000", "number"]
});

await contractCall({
  contractAddress: "ST1234...",
  contractName: "logic-forge",
  functionName: "set-variable",
  functionArgs: [systemId, "avg_volume", "1000000", "number"]
});
```

### Executing Rules
```typescript
// Execute a rule with market data
const ruleId = 0;
const inputData = `{
  "price": 44500,
  "volume": 1500000,
  "rsi": 45,
  "timestamp": "2024-01-15T10:30:00Z"
}`;

await contractCall({
  contractAddress: "ST1234...",
  contractName: "logic-forge",
  functionName: "execute-rule",
  functionArgs: [ruleId, inputData],
  postConditionMode: PostConditionMode.Allow
});
```

### Managing Permissions
```typescript
// Grant execution permissions to team members
const teamMember = "ST5678...";
const canRead = true;
const canExecute = true;
const canModify = false;
const canAdmin = false;

await contractCall({
  contractAddress: "ST1234...",
  contractName: "logic-forge",
  functionName: "grant-system-permission",
  functionArgs: [systemId, teamMember, canRead, canExecute, canModify, canAdmin]
});
```

## 🎨 Logic System Applications

The platform supports diverse logic applications:
- 📊 **Trading Systems**: Automated trading rules and risk management
- 🏢 **Business Logic**: Complex business rule processing
- 🤖 **IoT Automation**: Device control and sensor-based actions
- 🔒 **Access Control**: Dynamic permission and security systems
- 📝 **Content Management**: Automated content filtering and moderation
- 💰 **Financial Services**: Loan approval and risk assessment
- 🎮 **Game Logic**: Rule engines for games and simulations
- 👥 **Workflow Automation**: Business process automation

## 📊 Platform Analytics

Track logic system performance:
- Total logic systems created
- Rule execution statistics
- Success/failure rates
- Average execution times
- Most frequently used rules
- Variable update frequencies
- User engagement metrics
- System performance optimization

## 🔒 Security & Validation

- **Access Control**: Multi-tier permission system with audit trails
- **Condition Validation**: Secure condition parsing and evaluation
- **Variable Safety**: Type checking and constant protection
- **Execution Isolation**: Sandboxed rule execution environment
- **Fee Protection**: Economic barriers prevent spam and abuse
- **State Consistency**: Atomic operations ensure data integrity

## 🚀 Advanced Features

### Custom Operators
Extend the logic engine with domain-specific operators.

### Rule Priorities
Control execution order with priority-based rule scheduling.

### Variable Types
Support for different data types with validation.

### Execution History
Complete audit trail of all rule executions.

### Analytics Dashboard
Real-time performance metrics and insights.

## 🤝 Contributing

1. Fork the repository
2. Create feature branch (`git checkout -b feature/LogicFeature`)
3. Commit changes (`git commit -m 'Add LogicFeature'`)
4. Push to branch (`git push origin feature/LogicFeature`)
5. Open a Pull Request

### Development Guidelines

- Follow logic system design patterns
- Implement comprehensive condition validation
- Document rule syntax and operators
- Test with complex logic scenarios
- Optimize for gas efficiency

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🆘 Support & Resources

- 📖 [Clarity Documentation](https://docs.stacks.co/clarity)
- 🛠️ [Clarinet Documentation](https://docs.hiro.so/clarinet)
- 💬 [Stacks Discord](https://discord.gg/stacks)
- 🐦 [Twitter Updates](https://twitter.com/stacks)
- 📧 [Logic Support](mailto:logic@logic-forge.com)
- 📋 [Rule Templates](https://templates.logic-forge.com)

## 🔮 Logic Roadmap

- **Q1 2024**: Visual rule builder interface
- **Q2 2024**: Advanced condition operators and functions
- **Q3 2024**: Cross-system rule execution and events
- **Q4 2024**: AI-powered rule optimization and suggestions
- **2025**: Enterprise logic governance and compliance

## 🎉 Acknowledgments

- Stacks Foundation for blockchain logic infrastructure
- Clarity language development team
- Rule engine and expert system communities
- Logic programming framework contributors
- Business rules management specialists
- Open source automation tool developers

---

**Create logic, automate decisions, optimize outcomes** 🧠⚡🎯

**Powered by Stacks blockchain reliability** 🔗⚡🧠
