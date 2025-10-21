from flask import Flask
import psycopg2
import time
import os

app = Flask(__name__)

def get_db_connection():
    try:
        conn = psycopg2.connect(
            host="postgres-db",  # имя контейнера в сети
            database="mydatabase",
            user="myuser",
            password="mypassword",
            connect_timeout=5
        )
        return conn
    except Exception as e:
        print(f"Database connection error: {e}")
        raise

@app.route('/')
def index():
    try:
        conn = get_db_connection()
        cur = conn.cursor()
        cur.execute('SELECT name FROM users;')
        users = cur.fetchall()
        cur.close()
        conn.close()

        user_list = [user[0] for user in users]
        
        html_response = f"""
        <html>
        <body>
            <h1>Hello from Flask + PostgreSQL!</h1>
            <h2>Current users in DB:</h2>
            <ul>
                {''.join([f'<li>{user}</li>' for user in user_list])}
            </ul>
        </body>
        </html>
        """
        return html_response
        
    except Exception as e:
        error_html = f"""
        <html>
        <body>
            <h1>Error connecting to database</h1>
            <p>Error: {str(e)}</p>
            <p>Check if PostgreSQL container is running and accessible.</p>
        </body>
        </html>
        """
        return error_html

if __name__ == '__main__':
    # Ждем немного перед запуском, чтобы БД успела запуститься
    time.sleep(5)
    app.run(host='0.0.0.0', port=5000, debug=True)