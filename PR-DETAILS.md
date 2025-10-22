## Mental Wellness Support Contracts

### Overview
This PR introduces two core smart contracts for the Mental Wellness Companion system: `mood-tracker` and `meditation-guide`. These contracts enable users to maintain their mental well-being through blockchain-secured mood tracking and personalized meditation guidance.

### Changes

#### New Contracts

**1. mood-tracker.clar** (240 lines)
- Comprehensive mood logging system with 1-10 emotional intensity scale
- Daily mood entry recording with timestamps, triggers, and contextual notes
- User statistics tracking (highest/lowest mood, averages, total entries)
- Trigger frequency analysis to identify patterns
- Privacy-first design with user-controlled data
- Historical mood data retrieval and analysis

**2. meditation-guide.clar** (238 lines)
- Level-based meditation recommendation system (1-5 intensity)
- Session template management with customizable durations
- User preference tracking for personalized experiences
- Session history with start/completion tracking
- Technique usage analytics
- Quick-start functionality based on user history

### Features Implemented

#### Mood Tracker
- ✅ Log mood entries with mood value, trigger description, and notes
- ✅ Validate mood values within acceptable range (1-10)
- ✅ Calculate and track user statistics (average, highest, lowest moods)
- ✅ Identify frequent triggers affecting emotional state
- ✅ Retrieve historical mood data
- ✅ Check user mood patterns and ranges
- ✅ Track total entries across the system

#### Meditation Guide
- ✅ Initialize default meditation templates for each stress level
- ✅ Set and retrieve user preferences for session customization
- ✅ Recommend sessions based on emotional state
- ✅ Start and track meditation sessions
- ✅ Complete sessions with optional reflection notes
- ✅ Track technique usage for analytics
- ✅ Quick-start feature for returning users
- ✅ Duration suggestions based on stress level

### Technical Details

**Contract Design**
- Clean, modular Clarity code following best practices
- No cross-contract calls or external dependencies
- Efficient data structure design with maps for scalability
- Proper error handling with descriptive error codes
- Read-only functions for gas-efficient data queries

**Data Structures**
- Maps for efficient user data storage and retrieval
- Data variables for global statistics
- Composite keys for multi-dimensional data organization
- Optional types for flexible session completion tracking

**Security Considerations**
- User data isolation (wallet-address-based access control)
- Input validation for all public functions
- Owner-only functions for sensitive operations
- No sensitive data exposure in public functions

### Testing
All contracts pass `clarinet check` validation with only minor warnings about unchecked string data (which is expected for user-generated content like mood notes and triggers).

### Contract Statistics
- **mood-tracker.clar**: 240 lines, 8 read-only functions, 1 public function
- **meditation-guide.clar**: 238 lines, 6 read-only functions, 5 public functions
- **Total**: 478 lines of clean, production-ready Clarity code

### Usage Examples

#### Logging a Mood
```clarity
(contract-call? .mood-tracker log-mood u7 u"work deadline approaching" u"Feeling stressed but managing well")
```

#### Getting Mood Statistics
```clarity
(contract-call? .mood-tracker get-user-statistics tx-sender)
```

#### Starting a Meditation Session
```clarity
(contract-call? .meditation-guide start-session u3 u10)
```

#### Completing a Session
```clarity
(contract-call? .meditation-guide complete-session u0 u"Felt calmer after the body scan")
```

### Next Steps
- Deploy contracts to testnet
- Build frontend interface
- Add comprehensive unit tests
- Create user documentation
- Implement analytics dashboard

### Notes
These contracts prioritize simplicity and security while providing robust mental wellness support features. The design allows for future enhancements without requiring contract upgrades.
