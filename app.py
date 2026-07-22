from flask import Flask, render_template, request, redirect, url_for
import mysql.connector

app = Flask(__name__)

def get_db_connection():
    return mysql.connector.connect(
        host="localhost",
        user="root",
        password="root123",  # CHANGE TO YOUR ACTUAL MYSQL PASSWORD
        database="port_logistics"
    )

# 1. Load data directly into the dashboard view
@app.route('/')
def index():
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    query = """
        SELECT id, container_number, vessel_name, status, arrival_date,
               DATEDIFF(CURDATE(), arrival_date) AS days_at_port,
               calculate_demurrage(arrival_date, CURDATE()) AS late_fee
        FROM containers;
    """
    cursor.execute(query)
    containers_list = cursor.fetchall()
    cursor.close()
    conn.close()
    return render_template('index.html', containers=containers_list)

@app.route('/add_container', methods=['POST'])
def add_container():
    container_number = request.form['container_number'].strip()
    vessel_name = request.form['vessel_name'].strip()
    arrival_date = request.form['arrival_date']
    
    conn = get_db_connection()
    cursor = conn.cursor()
    try:
        # Check if this container is already sitting in the terminal as 'Pending' or 'Flagged'
        check_query = "SELECT id FROM containers WHERE container_number = %s AND status != 'Cleared'"
        cursor.execute(check_query, (container_number,))
        exists = cursor.fetchone()
        
        if exists:
            print(f"Container {container_number} is already active in the port.")
            cursor.close()
            conn.close()
            return redirect(url_for('index'))

        # Insert new cargo entry safely
        query = """
            INSERT INTO containers (container_number, vessel_name, arrival_date, status)
            VALUES (%s, %s, %s, 'Pending')
        """
        cursor.execute(query, (container_number, vessel_name, arrival_date))
        conn.commit()
    except Exception as e:
        conn.rollback()
        print(f"Insert failed. Rolling back transaction: {e}")
        
        # Safely reset the auto-increment counter using the open connection
        try:
            cursor.execute("SELECT MAX(id) FROM containers")
            max_id = cursor.fetchone()[0]
            next_id = (max_id + 1) if max_id else 1
            cursor.execute(f"ALTER TABLE containers AUTO_INCREMENT = {next_id}")
            conn.commit()
        except Exception as reset_err:
            print(f"Could not reset auto-increment index: {reset_err}")
            
    finally:
        cursor.close()
        conn.close()
        
    return redirect(url_for('index'))

@app.route('/clear/<int:container_id>', methods=['POST'])
def clear_container(container_id):
    conn = get_db_connection()
    cursor = conn.cursor()
    try:
        cursor.callproc('clear_container_cargo', [container_id])
        conn.commit()
    except Exception as e:
        conn.rollback()
        print(f"Clear operation failed. Rolling back transaction: {e}")
    finally:
        cursor.close()
        conn.close()
        
    return redirect(url_for('index'))
if __name__ == '__main__':
    app.run(debug=True, port=5000)