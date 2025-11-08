# EventHub Portal Project Details

## Project Overview
EventHub is a web-based event management system that allows users to browse, register, and manage various academic and technical events like workshops, seminars, and competitions.

## Technologies Used
- **Backend**: Java (JSP/Servlet)
- **Database**: MySQL 8+
- **Web Server**: Apache Tomcat 10.1
- **Frontend**: HTML5, CSS3, JavaScript
- **Authentication**: Custom JWT-free authentication using session management
- **Security**: SHA-256 password hashing

## Core Modules

## Registration Code Generation
The system generates unique registration codes for each event registration using the following process:

1. **Generation Method** (`DB.generateRegCode()`)
   ```java
   // In DB.java
   public static String generateRegCode() {
       String u = UUID.randomUUID().toString().replace("-", "");
       return "REG" + u.substring(0, 10).toUpperCase();
   }
   ```

2. **Code Format**
   - Prefix: "REG"
   - Body: 10 characters from UUID (uppercase)
   - Example: REG3A9F1B2C4D

3. **Implementation Details**
   - Uses Java's UUID.randomUUID() for randomness
   - Ensures uniqueness through database constraint
   - Stored in registrations.reg_code column (VARCHAR(32))

4. **Usage Flow**
   - Generated when user registers for event
   - Stored in database with registration details
   - Used for tracking and feedback submission
   - Visible in admin panel for registration management

5. **Security Features**
   - ~40 bits of randomness (collision extremely unlikely)
   - Database enforces uniqueness constraint
   - Non-sequential (prevents enumeration attacks)
   - Used as reference in feedback system

### 1. User Management
- **Features**:
  - User registration and login
  - Profile management
  - Password hashing for security
  - Session-based authentication
- **Key Files**:
  - `login.jsp`, `signup.jsp`, `profile.jsp`
  - `UserDAO.java` for database operations
  - Users table in MySQL

### 2. Event Management (Admin)
- **Features**:
  - Create, edit, delete events
  - Manage event details (title, date, venue, etc.)
  - Upload/manage event images
  - Track registrations
- **Key Files**:
  - `admin/events.jsp`
  - `admin/dashboard.jsp`
  - `EventDAO.java`
  - Events table in MySQL

### 3. Event Browsing & Registration (Users)
- **Features**:
  - Browse all events with filters
  - Search by name, category, date
  - Event registration
  - View registration details
- **Key Files**:
  - `events.jsp`, `event.jsp`
  - `register.jsp`
  - `my-registrations.jsp`
  - Registrations table in MySQL

### 4. Feedback System
- **Features**:
  - Submit event feedback
  - Rate events
  - Comment system
- **Key Files**:
  - `feedback.jsp`
  - Feedback table in MySQL

## Database Structure
1. **users**
   - Stores user accounts and credentials
   - Fields: id, name, email, password_hash, created_at

2. **events**
   - Stores event information
   - Fields: id, title, category, description, event_date, event_time, venue, price, image_url

3. **registrations**
   - Tracks event registrations
   - Fields: id, reg_code, event_id, user_id, name, email, mobile, college, notes

4. **feedback**
   - Stores user feedback for events
   - Fields: id, reg_code, event_id, user_id, rating, comments

## User Roles
1. **Regular Users**
   - Browse events
   - Register for events
   - View their registrations
   - Submit feedback

2. **Administrators**
   - All regular user capabilities
   - Manage events (CRUD operations)
   - View all registrations
   - Access admin dashboard

## Security Features
1. **Password Security**
   - SHA-256 hashing for all passwords
   - No plain-text password storage

2. **Session Management**
   - Secure session handling
   - Auto-logout on inactivity

3. **Access Control**
   - Role-based access control
   - Protected admin routes

## Project Structure
```
EventsPortal/
├── admin/              # Admin panel JSPs
├── assets/
│   ├── css/           # Stylesheets
│   ├── js/            # JavaScript files
│   └── images/        # Event images
├── WEB-INF/
│   ├── classes/       # Compiled Java classes
│   ├── src/          # Java source files
│   ├── jspf/         # JSP fragments
│   └── web.xml       # Web configuration
└── *.jsp             # Main JSP pages
```

## Key Features for Presentation
1. **User-Friendly Interface**
   - Clean, responsive design
   - Easy navigation
   - Search and filter capabilities

2. **Admin Dashboard**
   - Quick overview of system stats
   - Easy event management
   - Registration tracking

3. **Event Management**
   - Flexible event creation
   - Image management
   - Multiple event categories

4. **Registration System**
   - Simple registration process
   - Automatic confirmation
   - Registration tracking

## Technical Highlights
1. **Database Design**
   - Normalized tables
   - Proper relationships
   - Efficient queries

2. **Code Organization**
   - MVC-like structure
   - DAO pattern for database
   - Reusable components

3. **Security Implementation**
   - Secure authentication
   - Protected routes
   - Data validation

## Presentation Tips
1. **Demo Flow**
   - Start with user registration
   - Show event browsing
   - Demonstrate registration process
   - Switch to admin panel
   - Show event management

2. **Key Points to Emphasize**
   - User-friendly interface
   - Security features
   - Admin capabilities
   - Scalable design

3. **Technical Discussion**
   - Database design choices
   - Security implementations
   - Code organization
   - Future enhancements

## Future Enhancements
1. **Potential Additions**
   - Payment integration
   - Email notifications
   - Mobile app version
   - Advanced analytics

2. **Technical Improvements**
   - API-based architecture
   - Enhanced security
   - Performance optimization
   - Mobile responsiveness