# Agentic Platform Foundation Architecture

## 🎯 The Vision

**"Meeting Queen"** - An AI agent that understands your work context across meetings, emails, and messages, and can take intelligent actions on your behalf through any interface (iOS app, desktop app, iMessage chat).

### End State Example Flow:
1. User has a meeting → Auto-transcribed and analyzed
2. Agent identifies 3 action items from the meeting
3. User receives iMessage: "Hey! I added 3 tasks from your standup to your list. Want to review?"
4. User replies: "Move the API docs task to high priority"
5. Task updated across iOS app, desktop app, and server
6. Agent later: "The API you discussed is now live. Should I update the task status?"

## 🏗️ Core Architectural Principles

### 1. **Command-Query Responsibility Segregation (CQRS)**
All actions are commands that can be expressed as:
- Natural language (iMessage/chat)
- GUI interactions (iOS/desktop)
- Agent decisions (automated)
- API calls (integrations)

### 2. **Event-Driven Architecture**
Everything that happens is an event. Events drive:
- Real-time sync across devices
- Agent decision-making
- Audit trails
- Undo/redo capabilities

### 3. **Interface-Agnostic Core**
The business logic doesn't care if the command came from iMessage, iOS, desktop, or an agent.

### 4. **Agent-First API Design**
If an agent can't do it programmatically, humans shouldn't have to do it manually.

---

## 📐 Layered Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    INTERFACE LAYER                           │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐   │
│  │ iMessage │  │   iOS    │  │ Desktop  │  │ Webhooks │   │
│  │  Client  │  │   App    │  │   App    │  │   API    │   │
│  └──────────┘  └──────────┘  └──────────┘  └──────────┘   │
└────────────────────┬────────────────────────────────────────┘
                     │ All speak same protocol
                     ▼
┌─────────────────────────────────────────────────────────────┐
│                   COMMAND LAYER                              │
│  ┌─────────────────────────────────────────────────────┐   │
│  │  Natural Language Processor (NLP → Commands)        │   │
│  │  - "Add task" → CreateTaskCommand                   │   │
│  │  - "What's next?" → QueryUpcomingTasksCommand       │   │
│  └─────────────────────────────────────────────────────┘   │
│  ┌─────────────────────────────────────────────────────┐   │
│  │  Command Router & Validator                          │   │
│  │  - Permission checks                                 │   │
│  │  - Rate limiting                                     │   │
│  │  - Idempotency                                       │   │
│  └─────────────────────────────────────────────────────┘   │
└────────────────────┬────────────────────────────────────────┘
                     │
                     ▼
┌─────────────────────────────────────────────────────────────┐
│                   AGENT LAYER                                │
│  ┌─────────────────────────────────────────────────────┐   │
│  │  Agent Orchestrator (Meeting Queen)                  │   │
│  │  - Context understanding (RAG over user data)        │   │
│  │  - Decision making (when to act proactively)         │   │
│  │  - Tool selection (which command to execute)         │   │
│  └─────────────────────────────────────────────────────┘   │
│  ┌─────────────────────────────────────────────────────┐   │
│  │  Tool Registry (Extensible)                          │   │
│  │  - TaskManager, EmailSender, MeetingScheduler        │   │
│  │  - n8n executor, API caller, Code runner             │   │
│  └─────────────────────────────────────────────────────┘   │
└────────────────────┬────────────────────────────────────────┘
                     │
                     ▼
┌─────────────────────────────────────────────────────────────┐
│                   DOMAIN LAYER                               │
│  ┌─────────────────────────────────────────────────────┐   │
│  │  Domain Models (Pure business logic)                 │   │
│  │  - Task, Meeting, Email, ActionItem, Project         │   │
│  └─────────────────────────────────────────────────────┘   │
│  ┌─────────────────────────────────────────────────────┐   │
│  │  Command Handlers (Execute business logic)           │   │
│  │  - CreateTaskHandler, UpdateTaskHandler              │   │
│  │  - Each emits events on success                      │   │
│  └─────────────────────────────────────────────────────┘   │
└────────────────────┬────────────────────────────────────────┘
                     │
                     ▼
┌─────────────────────────────────────────────────────────────┐
│                   DATA LAYER                                 │
│  ┌─────────────────────────────────────────────────────┐   │
│  │  Event Store (Source of truth)                       │   │
│  │  - Every change is an event                          │   │
│  │  - Full audit trail, time travel debugging           │   │
│  └─────────────────────────────────────────────────────┘   │
│  ┌─────────────────────────────────────────────────────┐   │
│  │  Read Models (Optimized for queries)                 │   │
│  │  - Materialized views from events                    │   │
│  │  - Denormalized for performance                      │   │
│  └─────────────────────────────────────────────────────┘   │
│  ┌─────────────────────────────────────────────────────┐   │
│  │  Vector Store (For agent context/RAG)                │   │
│  │  - Meeting transcripts, emails, documents            │   │
│  │  - Semantic search for agent decision-making         │   │
│  └─────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────┘
```

---

## 🔑 Key Abstractions

### 1. **Command Protocol**

Every action in the system implements this:

```swift
protocol Command {
    associatedtype Result
    var commandId: UUID { get }
    var userId: String { get }
    var timestamp: Date { get }
    var source: CommandSource { get } // .ios, .desktop, .imessage, .agent
}

enum CommandSource {
    case ios(deviceId: String)
    case desktop(sessionId: String)
    case imessage(conversationId: String)
    case agent(agentId: String, reasoning: String)
    case api(apiKey: String)
}

// Examples:
struct CreateTaskCommand: Command {
    let commandId: UUID
    let userId: String
    let timestamp: Date
    let source: CommandSource

    // Domain data
    let title: String
    let dueDate: Date?
    let priority: Priority
    let sourceReference: Reference? // Link to meeting, email, etc.
}

struct UpdateTaskPriorityCommand: Command {
    let commandId: UUID
    let userId: String
    let timestamp: Date
    let source: CommandSource

    let taskId: String
    let newPriority: Priority
    let reason: String? // Agent can explain why
}
```

### 2. **Event Protocol**

Every state change emits an event:

```swift
protocol DomainEvent {
    var eventId: UUID { get }
    var userId: String { get }
    var timestamp: Date { get }
    var causedBy: UUID { get } // CommandId that caused this
}

// Examples:
struct TaskCreatedEvent: DomainEvent {
    let eventId: UUID
    let userId: String
    let timestamp: Date
    let causedBy: UUID

    let task: Task
    let sourceReference: Reference?
}

struct TaskPriorityChangedEvent: DomainEvent {
    let eventId: UUID
    let userId: String
    let timestamp: Date
    let causedBy: UUID

    let taskId: String
    let oldPriority: Priority
    let newPriority: Priority
    let reason: String?
}
```

### 3. **Tool/Skill Protocol**

Agents use tools to accomplish tasks:

```swift
protocol AgentTool {
    var name: String { get }
    var description: String { get } // For LLM to understand when to use
    var parameters: [ToolParameter] { get }
    var requiredPermissions: [Permission] { get }

    func execute(parameters: [String: Any], context: AgentContext) async throws -> ToolResult
}

// Example:
class CreateTaskTool: AgentTool {
    let name = "create_task"
    let description = "Create a new task with title, optional due date, and priority"
    let parameters = [
        ToolParameter(name: "title", type: .string, required: true),
        ToolParameter(name: "dueDate", type: .date, required: false),
        ToolParameter(name: "priority", type: .enum(["low", "medium", "high"]), required: false)
    ]
    let requiredPermissions = [.createTask]

    func execute(parameters: [String: Any], context: AgentContext) async throws -> ToolResult {
        let title = parameters["title"] as! String
        let dueDate = parameters["dueDate"] as? Date
        let priority = parameters["priority"] as? Priority ?? .medium

        let command = CreateTaskCommand(
            commandId: UUID(),
            userId: context.userId,
            timestamp: Date(),
            source: .agent(agentId: context.agentId, reasoning: context.reasoning),
            title: title,
            dueDate: dueDate,
            priority: priority,
            sourceReference: context.sourceReference
        )

        return try await commandBus.execute(command)
    }
}
```

### 4. **Universal Reference System**

Everything can reference everything:

```swift
enum Reference {
    case meeting(id: String, timestamp: TimeInterval? = nil)
    case email(id: String, threadId: String? = nil)
    case task(id: String)
    case actionItem(id: String)
    case message(conversationId: String, messageId: String)
    case document(id: String)
    case person(id: String)

    var uri: String {
        switch self {
        case .meeting(let id, let timestamp):
            return "her://meeting/\(id)\(timestamp.map { "?t=\($0)" } ?? "")"
        case .email(let id, let threadId):
            return "her://email/\(id)\(threadId.map { "?thread=\($0)" } ?? "")"
        // ... etc
        }
    }
}

// Usage:
let task = Task(
    title: "Review API docs",
    sourceReference: .meeting(id: "mtg-123", timestamp: 1847.5) // Links to specific moment in meeting
)
```

---

## 🔐 Permission & Safety System

Agents need guardrails:

```swift
struct AgentPermissions {
    let canCreateTasks: Bool
    let canUpdateTasks: Bool
    let canDeleteTasks: Bool
    let canSendEmails: Bool
    let canScheduleMeetings: Bool
    let canExecuteCode: Bool // ⚠️ Dangerous
    let canSpendMoney: Bool  // ⚠️ Very dangerous

    // Limits
    let maxTasksPerDay: Int
    let maxEmailsPerDay: Int
    let requiresApprovalFor: [ActionType]
}

enum ApprovalStatus {
    case autoApproved
    case pendingUserApproval(expiresAt: Date)
    case approved(by: String, at: Date)
    case rejected(by: String, at: Date, reason: String)
}

struct AgentAction {
    let actionId: UUID
    let agentId: String
    let tool: String
    let parameters: [String: Any]
    let reasoning: String // Agent explains why
    let approvalStatus: ApprovalStatus
    let executedAt: Date?
}
```

---

## 💬 Natural Language → Command Pipeline

```swift
protocol NLPProcessor {
    func parse(message: String, context: ConversationContext) async throws -> [IntentWithConfidence]
}

struct IntentWithConfidence {
    let intent: Intent
    let confidence: Double // 0.0 - 1.0
    let extractedEntities: [String: Any]
}

enum Intent {
    case createTask(title: String, dueDate: Date?, priority: Priority?)
    case updateTask(taskId: String?, updates: [TaskUpdate])
    case queryTasks(filters: TaskFilters)
    case scheduleMeeting(title: String, participants: [String], when: Date?)
    case sendEmail(to: [String], subject: String?, body: String?)
    case askQuestion(question: String)
    case clarificationNeeded(ambiguity: String)
}

class MessageRouter {
    func route(message: String, from: User, via: Interface) async throws -> Response {
        // 1. Parse natural language
        let intents = try await nlpProcessor.parse(message, context: conversationContext)

        // 2. Handle ambiguity
        guard let topIntent = intents.first, topIntent.confidence > 0.7 else {
            return .clarificationNeeded("Did you mean: \(intents.map { $0.intent.description })")
        }

        // 3. Check permissions
        guard user.hasPermission(for: topIntent.intent) else {
            return .permissionDenied("You don't have permission to do that")
        }

        // 4. Convert to command
        let command = try intentToCommand(topIntent)

        // 5. Execute
        let result = try await commandBus.execute(command)

        // 6. Generate natural language response
        return try await responseGenerator.generate(from: result, context: conversationContext)
    }
}
```

---

## 🔄 Real-Time Sync Architecture

```swift
// Server-side (Firebase Cloud Functions / Custom Backend)
class EventBroadcaster {
    func broadcast(event: DomainEvent) async {
        // 1. Save to event store
        try await eventStore.append(event)

        // 2. Update read models
        try await readModelUpdater.apply(event)

        // 3. Notify all connected clients for this user
        await realtimeChannel.publish(
            channel: "user:\(event.userId):events",
            message: event
        )

        // 4. Trigger agent reactions if needed
        if event.requiresAgentAttention {
            await agentOrchestrator.notify(event)
        }

        // 5. Send push notifications if needed
        if event.requiresNotification {
            await notificationService.send(event)
        }
    }
}

// Client-side (iOS/Desktop)
class RealtimeSync {
    func connect(userId: String) {
        socket.subscribe("user:\(userId):events") { event in
            // 1. Update local cache
            localCache.apply(event)

            // 2. Update UI reactively
            NotificationCenter.default.post(
                name: .dataChanged,
                object: event
            )
        }
    }
}
```

---

## 🤖 Agent Decision-Making Architecture

```swift
class AgentOrchestrator {
    let llm: LLMClient // GPT-4, Claude, etc.
    let vectorStore: VectorStore
    let toolRegistry: ToolRegistry
    let permissionChecker: PermissionChecker

    func processEvent(_ event: DomainEvent) async throws {
        // 1. Should the agent react to this event?
        let shouldReact = try await decideIfShouldReact(event)
        guard shouldReact else { return }

        // 2. Gather relevant context
        let context = try await buildContext(for: event)

        // 3. Ask LLM what to do
        let decision = try await llm.decide(
            event: event,
            context: context,
            availableTools: toolRegistry.all,
            constraints: userPreferences
        )

        // 4. Check permissions
        guard permissionChecker.allows(decision) else {
            try await requestApproval(decision)
            return
        }

        // 5. Execute decision
        try await execute(decision)

        // 6. Notify user if appropriate
        if decision.shouldNotifyUser {
            try await sendNotification(decision)
        }
    }

    func buildContext(for event: DomainEvent) async throws -> AgentContext {
        var context = AgentContext()

        // Add recent events
        context.recentEvents = try await eventStore.query(
            userId: event.userId,
            limit: 50
        )

        // Add relevant documents via RAG
        context.relevantDocuments = try await vectorStore.search(
            query: event.description,
            limit: 5
        )

        // Add user preferences
        context.userPreferences = try await userPreferencesStore.get(event.userId)

        // Add current tasks/meetings/etc
        context.currentTasks = try await taskStore.query(userId: event.userId, status: .active)
        context.upcomingMeetings = try await meetingStore.query(userId: event.userId, after: Date())

        return context
    }
}
```

---

## 📊 Data Model Foundation

### Core Entities

```swift
// Task
struct Task {
    let id: String
    let userId: String
    let title: String
    let description: String?
    let status: TaskStatus
    let priority: Priority
    let dueDate: Date?
    let createdAt: Date
    let updatedAt: Date
    let sourceReference: Reference? // Where did this come from?
    let completedAt: Date?
    let tags: [String]
    let assignedTo: [String]
}

// Meeting
struct Meeting {
    let id: String
    let userId: String
    let title: String
    let startTime: Date
    let endTime: Date
    let participants: [Participant]
    let transcript: Transcript?
    let summary: String?
    let actionItems: [ActionItem]
    let relatedTasks: [Reference]
    let relatedEmails: [Reference]
    let recording: URL?
}

// ActionItem (extracted from meetings/emails)
struct ActionItem {
    let id: String
    let text: String
    let assignee: String?
    let dueDate: Date?
    let source: Reference // Meeting or email
    let confidence: Double // How sure are we this is an action?
    let status: ActionItemStatus
    let convertedToTask: Reference? // Link to task if created
}

// Email (synced from Gmail)
struct Email {
    let id: String
    let userId: String
    let threadId: String
    let from: EmailAddress
    let to: [EmailAddress]
    let subject: String
    let body: String
    let receivedAt: Date
    let labels: [String]
    let extractedActionItems: [ActionItem]
    let relatedMeetings: [Reference]
    let relatedTasks: [Reference]
}
```

### Event Sourcing Schema

```swift
// Event Store Schema (Firebase/PostgreSQL/etc)
struct StoredEvent {
    let eventId: UUID
    let userId: String
    let eventType: String // "TaskCreated", "TaskUpdated", etc.
    let timestamp: Date
    let causedBy: UUID // Command ID
    let payload: Data // JSON-encoded event
    let metadata: EventMetadata
}

struct EventMetadata {
    let source: CommandSource
    let ipAddress: String?
    let userAgent: String?
    let correlationId: UUID? // For tracing related events
}

// Read Model Schema (Optimized for queries)
struct TaskReadModel {
    let id: String
    let userId: String
    let title: String
    let status: String
    let priority: String
    let dueDate: Date?
    let createdAt: Date
    let updatedAt: Date
    let searchableText: String // For full-text search
    let version: Int // For optimistic locking
}
```

---

## 🚀 Implementation Phases

### Phase 1: Command & Event Foundation (Week 1-2)
**Goal:** Prove the architecture with Tasks only

- [ ] Define Command and Event protocols
- [ ] Implement CommandBus and EventBus
- [ ] Create Task domain model
- [ ] Implement CreateTaskCommand and TaskCreatedEvent
- [ ] Build simple event store (Firebase/Supabase)
- [ ] Test: iOS app can create task, desktop sees it in real-time

**Success Criteria:**
- Create task on iOS, see it on desktop instantly
- View event history for debugging

### Phase 2: Natural Language Interface (Week 3-4)
**Goal:** Enable iMessage control

- [ ] Build NLP processor (OpenAI function calling)
- [ ] Implement intent → command mapping
- [ ] Create iMessage webhook endpoint
- [ ] Build response generator
- [ ] Test: "Add task: review API docs" via iMessage works

**Success Criteria:**
- Send message to iMessage bot, task appears in app
- Bot responds with confirmation

### Phase 3: Agent Foundation (Week 5-6)
**Goal:** First autonomous agent action

- [ ] Build AgentOrchestrator
- [ ] Implement ToolRegistry
- [ ] Create first 3 tools (CreateTask, UpdateTask, QueryTasks)
- [ ] Build RAG system for context
- [ ] Test: After meeting ends, agent suggests tasks

**Success Criteria:**
- Agent detects meeting ended
- Agent analyzes transcript
- Agent proposes action items via iMessage
- User approves, tasks created

### Phase 4: Gmail Integration (Week 7-8)
**Goal:** Extend to email data

- [ ] Gmail API integration
- [ ] Email entity and events
- [ ] Action item extraction from emails
- [ ] Agent can suggest tasks from emails
- [ ] Test: Email arrives, agent creates related task

**Success Criteria:**
- Email syncs to platform
- Agent extracts action items
- Tasks linked to emails

### Phase 5: Desktop App (Week 9-10)
**Goal:** Feature parity on desktop

- [ ] Build Electron/Swift desktop app
- [ ] Connect to same backend
- [ ] Implement all views (tasks, meetings, emails)
- [ ] Test: Full CRUD from desktop

**Success Criteria:**
- Desktop app shows all data
- Changes sync to iOS/iMessage instantly

### Phase 6: Advanced Tools (Week 11-12)
**Goal:** Enable complex agent actions

- [ ] Implement n8n executor tool
- [ ] Add calendar integration (scheduling)
- [ ] Add email sending capability
- [ ] Build approval workflow for dangerous actions
- [ ] Test: Agent schedules follow-up meeting

**Success Criteria:**
- Agent can schedule meetings
- Agent can send emails (with approval)
- User can approve/reject via iMessage

---

## 🎯 Decision Log: Avoiding One-Way Doors

### ✅ Decisions That Keep Doors Open

1. **Command/Event Pattern**
   - Can add new interfaces without changing core
   - Can replay events for debugging/testing
   - Can add new event listeners anytime

2. **Tool Registry Pattern**
   - Easy to add new capabilities
   - Tools are isolated from each other
   - Can swap LLM providers

3. **Reference System**
   - Entities can link to anything
   - Supports future entity types
   - Deep linking across apps

4. **Permission System**
   - Can tighten security later
   - Granular control per action
   - Approval workflows for edge cases

5. **Multi-Model LLM Support**
   - Not locked to OpenAI
   - Can use Claude, local models, etc.
   - Can route different tasks to different models

### ⚠️ One-Way Doors to Watch Out For

1. **❌ Hardcoding Business Logic in UI**
   - Solution: Keep all logic in command handlers
   - Test: Can you execute any action via API/CLI?

2. **❌ Tight Coupling to Firebase**
   - Solution: Interface-based data layer
   - Test: Can swap to Supabase in a day?

3. **❌ Agent Prompt Hardcoding**
   - Solution: Store prompts in database
   - Test: Can update agent behavior without deploy?

4. **❌ Monolithic Event Schema**
   - Solution: Versioned events with migration
   - Test: Can we change TaskCreatedEvent without breaking old events?

5. **❌ Single LLM for Everything**
   - Solution: Tool-specific model selection
   - Test: Can GPT-4 handle complex tasks, GPT-3.5 simple ones?

---

## 🔧 Technology Stack Recommendations

### Backend
- **API:** Firebase Cloud Functions (start) → Dedicated Node.js/Go server (scale)
- **Database:** Firestore (start) → PostgreSQL with event sourcing (scale)
- **Vector Store:** Pinecone/Weaviate for RAG
- **Realtime:** Firebase Realtime Database or WebSocket server
- **Queue:** Cloud Tasks → BullMQ/RabbitMQ

### Frontend
- **iOS:** Current SwiftUI app (already built!)
- **Desktop:** Electron (web tech) or Swift (native macOS)
- **iMessage:** Apple Business Chat or custom iMessage app

### AI/Agent
- **LLM:** OpenAI GPT-4o (start) → Multi-model (Claude, local)
- **Embeddings:** OpenAI ada-002 → Custom fine-tuned
- **Agent Framework:** LangChain/LangGraph or custom

### Integrations
- **Email:** Gmail API
- **Calendar:** Google Calendar API
- **Automation:** n8n (self-hosted or cloud)

---

## 📖 Example Scenarios

### Scenario 1: Meeting → Tasks

```
[Meeting ends at 2:00 PM]

Agent thinks:
- Meeting "Standup" just ended
- Fetch transcript from last 15 minutes
- Extract action items using LLM
- Found 3 items with confidence > 0.8

Agent executes:
CreateTaskCommand(title: "Review API docs", source: .meeting(id: "mtg-123"))
CreateTaskCommand(title: "Update dashboard", source: .meeting(id: "mtg-123"))
CreateTaskCommand(title: "Deploy to staging", source: .meeting(id: "mtg-123"))

Agent messages:
[iMessage notification]
"Hey! I added 3 tasks from your standup:
1. Review API docs
2. Update dashboard
3. Deploy to staging
Want to adjust priorities?"

User replies: "Make #3 high priority"

Agent executes:
UpdateTaskPriorityCommand(taskId: "task-789", priority: .high)

Agent responds:
"Done! Deploy to staging is now high priority. Anything else?"
```

### Scenario 2: Email → Calendar

```
[Email arrives from boss@company.com]
Subject: "Can we sync on Q1 planning?"
Body: "Do you have 30 min this week to discuss Q1 roadmap?"

Agent thinks:
- Email is from my boss (high priority contact)
- Contains scheduling language: "30 min this week"
- Should proactively help

Agent executes:
AnalyzeCalendarTool → Finds 3 free slots

Agent messages:
"Your boss wants to sync on Q1 planning. I found these slots:
- Tomorrow 2-2:30 PM
- Thursday 10-10:30 AM
- Friday 3-3:30 PM

Want me to propose these times?"

User: "Suggest Thursday"

Agent executes:
DraftEmailTool → Creates draft reply
"Draft ready: 'Hi boss, Thursday 10-10:30 AM works great. I'll send a cal invite.'
Send it?"

User: "Send"

Agent executes:
SendEmailCommand → Sends email
CreateCalendarEventCommand → Creates event
SendCalendarInviteCommand → Sends invite

Agent confirms:
"Done! ✅ Email sent and calendar invite created."
```

### Scenario 3: Cross-Platform Consistency

```
User on iOS:
- Creates task "Buy milk"

[Event: TaskCreatedEvent broadcasts]

Desktop app:
- Receives event via WebSocket
- Updates UI reactively
- Shows "Buy milk" in task list

iMessage bot:
- Receives event
- Updates conversation context
- Now knows user has task "Buy milk"

User via iMessage:
"What's on my list?"

Bot:
"You have 4 tasks:
1. Buy milk (just added)
2. Review API docs (high priority)
..."
```

---

## 🧪 Testing Strategy

### Unit Tests
- Command handlers in isolation
- Event application to read models
- Tool execution with mocked LLM
- Permission checking logic

### Integration Tests
- Full command → event → read model flow
- Real LLM calls with recorded responses
- Multi-client sync scenarios

### Agent Tests
- Known input → expected tool calls
- Safety: Ensure agent can't exceed permissions
- Context: Agent uses relevant history

### End-to-End Tests
```
test('agent creates tasks from meeting') {
  // 1. Simulate meeting ending
  await simulateMeetingEnd(meetingId)

  // 2. Wait for agent to process
  await waitFor(() => agentProcessed(meetingId))

  // 3. Check tasks created
  const tasks = await getTasks()
  expect(tasks).toContainMatchingTask({ sourceReference: meetingId })

  // 4. Check user notified
  const messages = await getIMMessages()
  expect(messages).toContain('I added 3 tasks from your standup')
}
```

---

## 🎓 Key Learnings from Similar Systems

### From Notion
- ✅ Block-based data model is flexible
- ✅ Real-time sync is table stakes
- ❌ Too much freedom = decision paralysis

### From Linear
- ✅ Keyboard shortcuts make power users
- ✅ Fast search is critical
- ✅ AI can generate project updates

### From Superhuman
- ✅ Speed is a feature
- ✅ Opinionated UX can work
- ✅ Teach users shortcuts early

### From Zapier/n8n
- ✅ Visual workflow builders empower users
- ✅ Pre-built integrations > custom code
- ❌ Complex workflows are hard to debug

### From Siri/Alexa
- ✅ Natural language is powerful
- ❌ Low accuracy = user frustration
- ✅ Confirmation for important actions

---

## 🚦 Go/No-Go Checklist

Before building each phase, verify:

- [ ] Can this feature work via command/event?
- [ ] Can the agent execute this programmatically?
- [ ] Will this sync across all interfaces?
- [ ] Have we considered permissions/safety?
- [ ] Can we test this in isolation?
- [ ] Does this extend the data model cleanly?
- [ ] Will this work for 1 user? 1000 users?

---

## 📚 Further Reading

- **Event Sourcing:** Greg Young's "Event Sourcing Basics"
- **CQRS:** Martin Fowler's CQRS pattern
- **Agent Systems:** LangChain documentation, OpenAI Assistants API
- **Real-time Sync:** Figma's multiplayer blog posts
- **n8n Integration:** n8n workflow API documentation

---

**Last Updated:** 2025-11-15
**Status:** 🟢 Ready to begin Phase 1
**Next Step:** Implement Command/Event foundation for Tasks

