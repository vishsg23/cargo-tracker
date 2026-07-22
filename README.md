====================================================================
           PORT LOGISTICS & CARGO MANAGEMENT DASHBOARD             
====================================================================

1. PROJECT OVERVIEW
--------------------------------------------------------------------
The Port Logistics & Cargo Management System is a full-stack web 
application designed for maritime terminal operators. It automates 
container tracking, status management, storage fee calculation, 
and clearance logging in real-time.

The application combines a Flask (Python) web backend, a MySQL database 
powered by custom business logic (Functions, Triggers, and Stored 
Procedures), and a clean HTML5/CSS dashboard interface.


2. SYSTEM ARCHITECTURE & TECH STACK
--------------------------------------------------------------------
- Backend Framework: Python 3 (Flask)
- Database: MySQL / MariaDB (connected via mysql-connector-python)
- Frontend: HTML5, CSS3, Jinja2 Templating
- Developer Tools: Visual Studio Code, Git, GitHub


3. KEY FEATURES & CAPABILITIES
--------------------------------------------------------------------
A. Cargo Registration & Duplicate Prevention
   - Register incoming containers with unique 11-character container 
     numbers, vessel names, and arrival dates.
   - Prevents duplicate active entries: Checks if a container is already 
     sitting in the port with a 'Pending' or 'Flagged' status before 
     allowing re-entry.

B. Dynamic Late Fee (Demurrage) Calculation
   - Utilizes a custom MySQL deterministic function `calculate_demurrage()`.
   - Computes total days docked using `DATEDIFF(CURDATE(), arrival_date)`.
   - Automatically grants a 3-day free grace period and calculates 
     demurrage fees ($150/day) for any overdue days.

C. Automated Cargo Clearance Workflow
   - One-click cargo clearance via a dedicated Stored Procedure 
     `clear_container_cargo()`.
   - Executing clearance updates container status to 'Cleared' and logs 
     the official clearance date (`CURDATE()`).

D. Database-Level Audit Logging
   - An automated MySQL Trigger (`after_container_clearance`) fires 
     whenever a container transitions to 'Cleared'.
   - Automatically writes an event log into the `clearance_logs` table 
     without requiring extra application-level code.

E. Operational Dashboard Interface
   - Responsive HTML/CSS table interface displaying active and cleared 
     cargo inventory.
   - Visual Highlighting: Overdue containers (> 3 days docked) that remain 
     uncleared are visually flagged with custom warning rows.


4. PROJECT FILE STRUCTURE
--------------------------------------------------------------------
port_logistics/
│
├── app.py                  # Main Flask application (Routes, MySQL logic)
├── quries.sql              # Database setup script (Tables, Triggers, Functions)
├── README.md    # System overview and project documentation
└── templates/
    └── index.html          # Web dashboard interface template


5. HOW TO RUN THE APPLICATION
--------------------------------------------------------------------
1. Database Setup:
   - Run `queries.sql` in MySQL Workbench/Terminal to initialize 
     the database, tables, trigger, function, and stored procedure.

2. Application Setup:
   - Ensure Python and MySQL Connector are installed:
     pip install flask mysql-connector-python
   - Update `app.py` with your database credentials (password).

3. Start Server:
   - Run the application:
     python app.py
   - Open your browser and navigate to: http://127.0.0.1:5000/

====================================================================
