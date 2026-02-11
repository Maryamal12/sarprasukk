from flask import Flask, request, jsonify
import mysql.connector

app = Flask(__name__)

db = mysql.connector.connect(
    host="localhost",
    user="root",
    password="",
    database="sarpras_db"
)

@app.route('/login', methods=['POST'])
def login():
    data = request.json
    username = data.get('username')
    password = data.get('password')

    cursor = db.cursor(dictionary=True)
    query = "SELECT * FROM admin WHERE username=%s AND password=%s"
    cursor.execute(query, (username, password))
    user = cursor.fetchone()

    if user:
        return jsonify({
            "status": "success",
            "message": "Login berhasil"
        })
    else:
        return jsonify({
            "status": "error",
            "message": "Username atau Password salah"
        }), 401

# =========================
# ENDPOINT KIRIM PENGADUAN
# =========================
@app.route('/pengaduan', methods=['POST'])
def kirim_pengaduan():
    data = request.json

    kode = data.get('kode')
    nis = data.get('nis')
    kategori = data.get('kategori')
    ruang = data.get('ruang')
    kelas = data.get('kelas')
    deskripsi = data.get('deskripsi')

    if not all([kode, nis, kategori, ruang, kelas, deskripsi]):
        return jsonify({
            "status": "error",
            "message": "Data tidak lengkap"
        }), 400

    cursor = db.cursor()
    query = """
        INSERT INTO pengaduan
        (kode, nis, kategori, ruang, kelas, deskripsi, status)
        VALUES (%s, %s, %s, %s, %s, %s, %s)
    """
    cursor.execute(query, (
        kode, nis, kategori, ruang, kelas, deskripsi, "Menunggu"
    ))
    db.commit()

    return jsonify({
        "status": "success",
        "message": "Pengaduan berhasil dikirim"
    })

@app.route('/pengaduan/masuk', methods=['GET'])
def pengaduan_masuk():
    cursor = db.cursor(dictionary=True)
    query = "SELECT * FROM pengaduan WHERE status = %s ORDER BY created_at DESC"
    cursor.execute(query, ("Menunggu",))
    data = cursor.fetchall()

    return jsonify(data)

@app.route('/pengaduan/proses/<kode>', methods=['PUT'])
def proses_pengaduan(kode):
    cursor = db.cursor()
    query = "UPDATE pengaduan SET status=%s WHERE kode=%s"
    cursor.execute(query, ("Diproses", kode))
    db.commit()

    return jsonify({
        "status": "success",
        "message": "Pengaduan diproses"
    })

@app.route('/pengaduan/diproses', methods=['GET'])
def pengaduan_diproses():
    cursor = db.cursor(dictionary=True)
    query = "SELECT * FROM pengaduan WHERE status=%s ORDER BY created_at DESC"
    cursor.execute(query, ("Diproses",))
    data = cursor.fetchall()

    return jsonify(data)

@app.route('/pengaduan/selesai/<kode>', methods=['PUT'])
def selesai_pengaduan(kode):
    cursor = db.cursor()
    query = "UPDATE pengaduan SET status=%s WHERE kode=%s"
    cursor.execute(query, ("Selesai", kode))
    db.commit()

    return jsonify({
        "status": "success",
        "message": "Pengaduan selesai"
    })

@app.route('/pengaduan/selesai', methods=['GET'])
def pengaduan_selesai():
    cursor = db.cursor(dictionary=True)
    query = "SELECT * FROM pengaduan WHERE status=%s ORDER BY created_at DESC"
    cursor.execute(query, ("Selesai",))
    data = cursor.fetchall()

    return jsonify(data)

@app.route('/pengaduan/kode/<kode>', methods=['GET'])
def pengaduan_by_kode(kode):
    cursor = db.cursor(dictionary=True)
    query = """
        SELECT kode, nis, kategori, ruang, kelas, deskripsi, status, tanggapan
        FROM pengaduan
        WHERE kode = %s
        LIMIT 1
    """
    cursor.execute(query, (kode,))
    data = cursor.fetchone()

    if not data:
        return jsonify({
            "status": "error",
            "message": "Pengaduan tidak ditemukan"
        }), 404

    return jsonify(data)

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000, debug=True)
