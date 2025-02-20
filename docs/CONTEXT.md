# Productivity App Flow & Features

## Introduction

This document outlines the flow and key features of the productivity app, designed to help users focus on one task at a time using AI-driven prioritization and focus sessions.

## Tech Stack
-Frontend: Flutter
-Backend/Database: Supabase
-AI Processing: DeepSeek

## User Flow

### 1. Onboarding
- When the app is opened for the first time, the user is prompted to Sign Up or Sign In
- Users can sign up using their email
- Once authenticated, the user is redirected to the Main Dashboard

### 2. Main Dashboard
- Displays tasks sorted by AI-prioritized importance
- Users can:
  - Add tasks via "Quick Add" button
  - Chat with AI to add, modify, or prioritize tasks
  - View progress of completed focus sessions
- The dashboard is designed for clarity and ease of navigation

### 3. Adding Tasks
Users can add tasks in two ways:
- **Quick Add**: A simple button that allows for fast task input
- **Chat with AI**: A conversational interface where users can describe tasks in natural language

### 4. Focus Mode
When a user is ready to work on a task, they enter Focus Mode.

Features of Focus Mode:
- Blocks notifications for minimal distractions
- Starts a countdown timer for a structured work session
- Shows the current task prominently
- Allows pausing or stopping the session if necessary

### 5. Post-Focus Session
After completing a session:
- The user sees a summary of their progress
- They can choose to start another session or take a break
- AI may provide insights or recommendations based on past performance

## Key Features

### AI-Powered Task Prioritization
The app sorts tasks dynamically based on:
- Deadlines
- Importance
- User behavior & past completion rates
- AI predictions of urgency

### Task Management
- Edit or delete tasks easily
- Reorder tasks manually if needed
- Mark tasks as completed to track progress

### Focus & Productivity Tools
- Pomodoro-style timers to maintain focus
- Distraction blocking to help users stay on task
- Break reminders to encourage balanced productivity

### Progress & Insights
- Users receive session history to track completed tasks
- AI provides efficiency insights based on usage patterns
- Streaks & achievements encourage consistency

## Future Enhancements (Optional Features)
- Collaboration tools for team-based productivity
- Syncing across devices for seamless task management
- Integration with calendars & to-do apps
- Voice input for hands-free task management

## Database Schema

### Tables

#### Users
```sql
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    email TEXT UNIQUE NOT NULL,
    display_name TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    notification_preferences BOOLEAN DEFAULT true,
    focus_session_duration INTEGER DEFAULT 25, -- default pomodoro length in minutes
    break_duration INTEGER DEFAULT 5 -- default break length in minutes
);
```

#### Tasks
```sql
CREATE TABLE tasks (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    description TEXT,
    priority INTEGER CHECK (priority BETWEEN 1 AND 5),
    status TEXT CHECK (status IN ('pending', 'in_progress', 'completed')) DEFAULT 'pending',
    deadline TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    tags TEXT[] DEFAULT ARRAY[]::TEXT[]
);
```

#### FocusSessions
```sql
CREATE TABLE focus_sessions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    task_id UUID REFERENCES tasks(id) ON DELETE SET NULL,
    start_time TIMESTAMP WITH TIME ZONE NOT NULL,
    end_time TIMESTAMP WITH TIME ZONE,
    duration INTEGER NOT NULL, -- in minutes
    completed BOOLEAN DEFAULT false,
    interruptions INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT valid_time_range CHECK (end_time IS NULL OR end_time > start_time)
);
```

#### Analytics
```sql
CREATE TABLE analytics (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    date DATE NOT NULL,
    total_focus_time INTEGER DEFAULT 0, -- in minutes
    tasks_completed INTEGER DEFAULT 0,
    productivity_score DECIMAL CHECK (productivity_score BETWEEN 0 AND 100),
    insights TEXT[] DEFAULT ARRAY[]::TEXT[],
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, date)
);
```

### Database Features

#### Indexes
```sql
CREATE INDEX idx_tasks_user_id ON tasks(user_id);
CREATE INDEX idx_focus_sessions_user_id ON focus_sessions(user_id);
CREATE INDEX idx_focus_sessions_task_id ON focus_sessions(task_id);
CREATE INDEX idx_analytics_user_id ON analytics(user_id);
```

#### Row Level Security
```sql
-- Enable RLS on all tables
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE tasks ENABLE ROW LEVEL SECURITY;
ALTER TABLE focus_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE analytics ENABLE ROW LEVEL SECURITY;

-- Users can only access their own data
CREATE POLICY users_policy ON users
    FOR ALL USING (auth.uid()::text::uuid = id);

CREATE POLICY tasks_policy ON tasks
    FOR ALL USING (auth.uid()::text::uuid = user_id);

CREATE POLICY focus_sessions_policy ON focus_sessions
    FOR ALL USING (auth.uid()::text::uuid = user_id);

CREATE POLICY analytics_policy ON analytics
    FOR ALL USING (auth.uid()::text::uuid = user_id);
```

#### Automatic Updates
```sql
-- Automatically update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Add triggers for updated_at
CREATE TRIGGER update_users_updated_at
    BEFORE UPDATE ON users
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_tasks_updated_at
    BEFORE UPDATE ON tasks
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();
```

## Project Structure

```
productivity_app/
├── lib/
│   ├── main.dart
│   ├── app.dart
│   ├── config/
│   │   ├── theme.dart
│   │   ├── routes.dart
│   │   └── constants.dart
│   ├── core/
│   │   ├── services/
│   │   │   ├── auth_service.dart
│   │   │   ├── database_service.dart
│   │   │   ├── ai_service.dart
│   │   │   └── notification_service.dart
│   │   └── models/
│   │       ├── user.dart
│   │       ├── task.dart
│   │       ├── focus_session.dart
│   │       └── analytics.dart
│   ├── features/
│   │   ├── auth/
│   │   │   ├── screens/
│   │   │   ├── widgets/
│   │   │   └── controllers/
│   │   ├── dashboard/
│   │   │   ├── screens/
│   │   │   ├── widgets/
│   │   │   └── controllers/
│   │   ├── focus_mode/
│   │   │   ├── screens/
│   │   │   ├── widgets/
│   │   │   └── controllers/
│   │   └── analytics/
│   │       ├── screens/
│   │       ├── widgets/
│   │       └── controllers/
│   ├── shared/
│   │   ├── widgets/
│   │   ├── utils/
│   │   └── extensions/
│   └── generated/
├── test/
├── assets/
│   ├── images/
│   ├── fonts/
│   └── icons/
├── android/
├── ios/
├── web/
└── pubspec.yaml
```

## Development Plan

### Phase 1: Project Setup & Supabase Integration (2-3 weeks)
1. Initialize Flutter project with basic structure
2. Set up Supabase project and database
   - Create database tables and indexes
   - Configure Row Level Security (RLS)
   - Set up authentication policies
3. Implement Supabase authentication
   - Email sign-up/sign-in
   - Password reset flow
   - Session management
4. Create user profile management
   - Profile CRUD operations
   - User preferences storage
   - Avatar handling with Supabase storage

### Phase 2: Core Task Management (3-4 weeks)
1. Set up Supabase real-time subscriptions for tasks
2. Implement task CRUD operations using Supabase client
   - Create task with proper user_id
   - Read tasks with RLS filtering
   - Update task status and details
   - Delete tasks with cascading
3. Build task list UI with real-time updates
4. Add "Quick Add" task functionality
5. Implement task filtering and sorting using Postgres features

### Phase 3: Focus Mode (2-3 weeks)
1. Create focus session tracking in Supabase
   - Session start/end recording
   - Real-time session updates
   - Interruption tracking
2. Build timer functionality with background sync
3. Implement notification management
4. Design focus mode UI with real-time updates
5. Add offline support with local storage sync

### Phase 4: AI Integration (3-4 weeks)
1. Set up DeepSeek AI service
2. Create serverless functions in Supabase Edge Functions
   - Task prioritization algorithm
   - Natural language processing for task input
   - AI chat interface backend
3. Implement client-side AI features
4. Add task suggestions based on historical data
5. Create AI-powered task categorization

### Phase 5: Analytics & Insights (2-3 weeks)
1. Set up analytics tracking in Supabase
   - Create materialized views for performance
   - Implement aggregation functions
2. Build real-time progress visualization
   - Daily/weekly/monthly views
   - Task completion trends
3. Implement AI-driven insights using Edge Functions
4. Create achievement system with Postgres triggers
5. Add data export functionality

### Phase 6: Polish & Testing (2-3 weeks)
1. Implement comprehensive error handling
   - Supabase error states
   - Offline handling
   - Conflict resolution
2. Add proper loading states and animations
3. Implement thorough testing
   - Unit tests for Supabase operations
   - Integration tests for real-time features
   - Performance testing
4. Optimize Supabase queries and subscriptions
5. Add proper logging and monitoring
6. Implement data backup strategies

### Development Guidelines

#### Supabase Best Practices
- Use prepared statements for all database operations
- Implement proper error handling for all Supabase operations
- Utilize Supabase real-time features efficiently
- Follow RLS best practices for security
- Use appropriate indexes for performance
- Implement proper connection management

#### Code Organization
- Separate Supabase service layer
- Use repository pattern for data access
- Implement proper state management with real-time updates
- Follow clean architecture principles
- Maintain consistent error handling

#### Testing Strategy
- Unit test all Supabase operations
- Test RLS policies thoroughly
- Verify real-time subscription behavior
- Test offline functionality
- Performance test database queries

#### Security Considerations
- Implement proper authentication flows
- Use RLS policies consistently
- Sanitize all user inputs
- Handle sensitive data appropriately
- Regular security audits

#### Performance Optimization
- Optimize database queries
- Implement efficient real-time subscriptions
- Use appropriate caching strategies
- Monitor database performance
- Optimize asset delivery

Would you like to start with Phase 1? I can help you set up the Supabase project and implement the initial authentication flow.

## Conclusion

This productivity app offers a streamlined workflow focused on prioritization, distraction-free work, and AI-assisted task management. The structured flow ensures users can easily add, manage, and complete tasks while maximizing efficiency.
