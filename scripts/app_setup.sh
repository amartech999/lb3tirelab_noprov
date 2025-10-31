#!/bin/bash
sudo yum update -y
sudo yum install -y python3 git
cd /home/ec2-user
cat <<EOF > app.py
from flask import Flask, request, jsonify
import pymysql

app = Flask(__name__)

db_host = "${db_instance_ip}"
db_user = "root"
db_pass = "Password123!"
db_name = "testdb"

@app.route('/')
def index():
    return "Hello from App Tier!"

@app.route('/add_user', methods=['POST'])
def add_user():
    data = request.get_json()
    conn = pymysql.connect(host=db_host, user=db_user, password=db_pass, database=db_name)
    with conn.cursor() as cur:
        cur.execute("INSERT INTO users (name) VALUES (%s)", (data['name'],))
        conn.commit()
    conn.close()
    return jsonify({"message": "User added!"})

@app.route('/get_users')
def get_users():
    conn = pymysql.connect(host=db_host, user=db_user, password=db_pass, database=db_name)
    with conn.cursor() as cur:
        cur.execute("SELECT * FROM users")
        users = cur.fetchall()
    conn.close()
    return jsonify(users)

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=8080)
EOF

sudo pip3 install flask pymysql
nohup python3 app.py &
