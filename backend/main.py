import os
import joblib
import pandas as pd
import re
import google.generativeai as genai
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
from dotenv import load_dotenv
from typing import Optional

# --- 1. Load Environment ---
load_dotenv()
API_KEY = os.getenv("GEMINI_API_KEY")

if not API_KEY:
    raise ValueError("GEMINI_API_KEY tidak ditemukan di file .env!")

# --- 2. Konfigurasi Gemini ---
genai.configure(api_key=API_KEY)
gemini_model = genai.GenerativeModel('gemini-2.5-flash')

app = FastAPI(title="Pakar Mata Hybrid API")

# --- 3. Load Database Lokal ---
try:
    df_knowledge = joblib.load("hasil_prediksi_lengkap.pkl")
    print("Database .pkl berhasil dimuat.")
except FileNotFoundError:
    df_knowledge = pd.DataFrame()
    print("Peringatan: File .pkl tidak ditemukan!")

daftar_penyakit = ['katarak', 'glaukoma', 'iritasi', 'minus', 'silinder', 'belekan', 'rabun', 'pterygium']

# --- 4. Fungsi Pembersih (Ditambah pembersihan Markdown) ---
def clean_response(text):
    """Menghapus tag HTML dan karakter Markdown seperti ** atau #"""
    # 1. Hapus tag HTML
    text = re.sub(r'<.*?>', ' ', text)
    # 2. Hapus karakter Markdown Bold (**)
    text = text.replace('**', '')
    # 3. Hapus karakter Markdown list atau header jika ada
    text = re.sub(r'[#*_-]', '', text)
    # 4. Rapikan spasi
    text = re.sub(r'\s+', ' ', text).strip()
    return text

def get_disease(text):
    text = text.lower()
    for p in daftar_penyakit:
        if p in text:
            return p
    return None

class ChatRequest(BaseModel):
    message: str

# --- 5. Endpoint Chat Hybrid ---
@app.post("/chat")
async def chat(request: ChatRequest):
    user_query = request.message
    
    # LANGKAH 1: Deteksi Penyakit
    penyakit = get_disease(user_query)
    
    # LANGKAH 2: Cari di Knowledge Base Lokal
    local_response = None
    if not df_knowledge.empty and penyakit:
        mask = df_knowledge["question"].str.contains(penyakit, case=False, na=False)
        candidates = df_knowledge[mask]
        
        if not candidates.empty:
            raw_answer = candidates.sample(1)["answer"].values[0]
            local_response = clean_response(raw_answer)

    if local_response:
        return {
            "source": "Local Database",
            "disease": penyakit,
            "response": local_response
        }
    
    # LANGKAH 3: Fallback ke Gemini dengan Guardrail Ketat
    try:
        # Prompt Engineering untuk menjaga konteks
        instruction = (
            "Anda adalah asisten medis pakar kesehatan mata bernama 'Bot Mata'. "
            "Tugas Anda HANYA menjawab pertanyaan seputar kesehatan mata, penyakit mata, dan perawatan mata. "
            "Jika pengguna bertanya hal di luar kesehatan mata (seperti politik, masak, teknologi, atau sapaan umum yang tidak mengarah ke medis), "
            "jawablah dengan sopan bahwa Anda hanya bisa membantu seputar kesehatan mata. "
            "DILARANG menggunakan format Markdown seperti bold (**), italics, atau list. Jawablah dalam bentuk paragraf teks polos yang ramah."
        )
        
        prompt = f"{instruction}\n\nPertanyaan User: {user_query}"
        response = gemini_model.generate_content(prompt)
        
        # Bersihkan hasil akhir
        final_text = clean_response(response.text)
        
        return {
            "source": "Gemini AI",
            "disease": penyakit,
            "response": final_text
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

if __name__ == "__main__":
    import uvicorn
    port = int(os.getenv("PORT", 8000))
    uvicorn.run(app, host="0.0.0.0", port=port)