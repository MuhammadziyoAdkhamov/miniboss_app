# mini BOSS web versiyasini serverga joylash (Tizimon uchun)

Ilova telefon (APK) bilan bir xil. Ma'lumot o'sha API'dan keladi, alohida backend kerak emas.
Maqsad: `https://189-74-101-44.sslip.io/app/` manzilida ochilishi.

## Fayl
`release/miniboss-web-<versiya>.zip` (≈15 MB). Ichida `index.html`, `main.dart.js`, `sqlite3.wasm`, `drift_worker.js`, `assets/`, `canvaskit/` va boshqalar bor.
Paket `--base-href /app/` bilan yig'ilgan, shuning uchun aynan `/app/` yo'lida turishi kerak.

## 1. Fayllarni qo'yish
```bashw
sudo mkdir -p /var/www/miniboss/app
sudo unzip -o miniboss-web-1.0.5.zip -d /var/www/miniboss/app
sudo chown -R www-data:www-data /var/www/miniboss
```

## 2. nginx (API turgan `server { listen 443 ssl; ... }` blokiga)
```nginx
location /app/ {
    root /var/www/miniboss;            # fayllar: /var/www/miniboss/app/...
    try_files $uri $uri/ /app/index.html;
    expires 7d;                        # js/wasm/rasmlar keshda tursin
}
# Yangilanish darrov ko'rinishi uchun bu fayllar keshlanmaydi:
location ~ ^/app/(index\.html|flutter_bootstrap\.js|version\.json|manifest\.json)$ {
    root /var/www/miniboss;
    add_header Cache-Control "no-cache";
}
```
So'ng: `sudo nginx -t && sudo systemctl reload nginx`.

Agar nginx emas, boshqa server (Caddy, FastAPI StaticFiles) bo'lsa ham shu ikki qoida kifoya: `/app/` papkadan statik fayl, `index.html` keshsiz.

## 3. Tekshiruv
```bash
curl -sI https://189-74-101-44.sslip.io/app/ | head -1                 # 200
curl -sI https://189-74-101-44.sslip.io/app/sqlite3.wasm | grep -i content-type
#   application/wasm bo'lishi shart. Bo'lmasa /etc/nginx/mime.types ga
#   "application/wasm wasm;" qatorini qo'shib, nginx'ni qayta yuklang.
```
Brauzerda `https://189-74-101-44.sslip.io/app/` ochilganda kirish ekrani chiqishi kerak. Telefon raqami va parol APK'dagi bilan bir xil.

## Muhim
- **Bir manzil.** Sayt API bilan bir domenda bo'lgani uchun CORS kerak emas: ilova web'da so'rovlarni o'zi ochilgan serverga yuboradi. Sayt boshqa domenga qo'yilsa, API'da shu domen uchun CORS ochilishi kerak.
- **Sertifikat.** HTTPS sertifikati brauzer ishonadigan bo'lishi kerak. O'z-o'zidan imzolangan sertifikatda brauzer ogohlantirish chiqaradi, ilova esa API'ga ulana olmaydi. Domen (masalan `app.tizimon.uz`) va Let's Encrypt tavsiya etiladi; domen bo'lsa manzil `https://<domen>/app/` bo'ladi.
- **WebSocket.** Ilova `wss://<server>/ws` ga ulanadi (telefondagi bilan bir xil), qo'shimcha sozlash kerak emas.
- **Yangilash.** Yangi zip kelganda 1-qadamni qayta bajarish yetadi. Foydalanuvchi sahifani yangilasa, yangi versiya ochiladi.

## Ilova tomonida qilingan (web uchun)
- Server manzili web'da avtomatik: sayt qaysi serverdan ochilgan bo'lsa, o'sha.
- Excel hisobot brauzerda fayl bo'lib yuklanadi.
- Model va marker rasmlari brauzerdan ham yuklanadi (fayl yo'li emas, baytlar yuboriladi).
- Internetsiz rejim saqlanadi: brauzer bazasi (sqlite3.wasm) va yuborilmaganlar navbati.
- Kompyuterda tekshirildi: `/app/` ostida kirish ekrani ochiladi, telefon va keng ekranda. Haqiqiy serverga kirish sinab ko'rilmagan.
