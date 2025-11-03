# 🏆 Soulbound Achievement Badges

A Clarity smart contract for creating and managing non-transferable NFT achievement badges on the Stacks blockchain. Perfect for gamification, certifications, and milestone recognition! 🎮✨

## 🌟 Features

- 🔒 **Soulbound NFTs** - Achievement badges that cannot be transferred
- 🏅 **Multiple Difficulty Levels** - Bronze, Silver, Gold, and Legendary badges
- 📊 **Achievement Tracking** - Track user progress and badge counts
- 🎯 **Template System** - Create reusable achievement templates
- 👑 **Owner Controls** - Admin functions for awarding and managing achievements
- 📈 **User Statistics** - View achievement counts by difficulty level

## 🚀 Quick Start

### Deploy the Contract

```bash
clarinet deploy
```

### Award Your First Achievement

```bash
clarinet console
```

Then in the console:
```clarity
(contract-call? .soulbound-achievement-badges award-achievement 'ST1HTBVD3JG9C05J7HBJTHGR0GGW7KXW28M5JS8QE "first-login")
```

## 📋 Core Functions

### 🎖️ Award Achievement
```clarity
(award-achievement recipient achievement-type)
```
Awards a specific achievement badge to a user (owner only).

### 🏗️ Create Achievement Template
```clarity
(create-achievement-template achievement-type name description image difficulty)
```
Creates a new achievement template with metadata.

### 👀 Check User Achievements
```clarity
(get-user-achievements user-principal)
(get-user-achievement-counts user-principal)
```
View all badges owned by a user and their achievement statistics.

### 🔍 Verify Achievement Ownership
```clarity
(has-achievement user-principal achievement-type)
```
Check if a user has earned a specific achievement.

## 🎯 Pre-loaded Achievement Templates

The contract comes with 4 built-in achievement templates:

| Badge | Type | Difficulty | Description |
|-------|------|------------|-------------|
| 🥉 | `first-login` | Bronze | Welcome to the platform! |
| 🥈 | `early-adopter` | Silver | One of the first 100 users |
| 🥇 | `power-user` | Gold | Completed 50 platform actions |
| 🏆 | `legend` | Legendary | Exceptional contributions |

## 🛠️ Usage Examples

### Create a Custom Achievement
```clarity
(contract-call? .soulbound-achievement-badges create-achievement-template 
    "code-master" 
    "Code Master" 
    "Deployed 10 smart contracts successfully" 
    "https://example.com/code-master.png" 
    "gold")
```

### Award Multiple Achievements
```clarity
(contract-call? .soulbound-achievement-badges award-achievement 'ST1HTBVD3JG9C05J7HBJTHGR0GGW7KXW28M5JS8QE "first-login")
(contract-call? .soulbound-achievement-badges award-achievement 'ST1HTBVD3JG9C05J7HBJTHGR0GGW7KXW28M5JS8QE "early-adopter")
```

### Check Achievement Status
```clarity
(contract-call? .soulbound-achievement-badges has-achievement 'ST1HTBVD3JG9C05J7HBJTHGR0GGW7KXW28M5JS8QE "first-login")
```

## 🔐 Security Features

- ✅ **Non-transferable** - Badges are permanently bound to the earning address
- ✅ **Owner-only minting** - Only contract owner can award achievements  
- ✅ **Duplicate prevention** - Users cannot earn the same achievement twice
- ✅ **Template validation** - Only active achievement templates can be awarded

## 🎮 Integration Ideas

- **Gaming Platforms** - Reward player milestones and achievements
- **Educational Platforms** - Issue course completion certificates
- **DeFi Protocols** - Recognize user participation and loyalty
- **DAOs** - Acknowledge member contributions and roles
- **Social Platforms** - Gamify user engagement and activity

## 📊 Error Codes

| Code | Error | Description |
|------|-------|-------------|
| u100 | `err-owner-only` | Function restricted to contract owner |
| u101 | `err-not-token-owner` | Caller doesn't own the token |
| u102 | `err-token-not-found` | Token ID doesn't exist |
| u103 | `err-achievement-not-found` | Achievement template not found |
| u104 | `err-achievement-inactive` | Achievement template is disabled |
| u105 | `err-already-earned` | User already has this achievement |
| u106 | `err-transfer-not-allowed` | Soulbound tokens cannot be transferred |

## 🤝 Contributing

Feel free to submit issues and enhancement requests! This is an MVP designed to demonstrate soulbound NFT concepts.

---

Built with ❤️ using Clarity and Clarinet
```

**Git Commit Message:**
```
feat: implement soulbound achievement badges MVP with non-transferable NFTs
```

**GitHub Pull Request Title:**
```
🏆 Add Soulbound Achievement Badges Smart Contract MVP
```

**GitHub Pull Request Description:**
```
## 🎯 Summary
Implements a complete MVP for soulbound achievement badges - non-transferable NFTs that represent user achievements and milestones.

## ✨ What's Added
- **Soulbound NFT Contract** - Achievement badges that cannot be transferred between users
- **Achievement Template System** - Reusable templates for different types of achievements  
- **Multi-tier Difficulty System** - Bronze, Silver, Gold, and Legendary achievement levels
- **User Progress Tracking** - Track individual achievement counts and statistics
- **Admin Controls** - Owner-only functions for awarding badges and managing templates
- **Pre-loaded Templates** - 4 built-in achievement types ready to use

## 🔧 Technical Features
- Implements NFT trait for Stacks ecosystem compatibility
- Prevents duplicate achievements per user
- Comprehensive error handling and validation
- Clean, minimal code structure focused on core functionality
- Ready-to-deploy Clarinet project structure

## 🎮 Use Cases
Perfect for gamification, educational certificates, DeFi participation rewards, DAO contribution recognition, and social platform engagement.

## 📋 Files Changed
- `contracts/soulbound-achievement-badges.clar` - Main smart contract
- `README.md` - Complete documentation and usage guide

Ready for testing and deployment! 🚀



