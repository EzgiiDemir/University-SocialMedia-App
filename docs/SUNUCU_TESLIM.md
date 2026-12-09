# ARUVERSE — Sunucu Teslim Notu

Bu klasör ARUVERSE'in sunucuya kurulacak sürümüdür. Kaynak kod, sunucu
ayarları ve hazır derlenmiş web uygulaması tek pakette; sunucuda Flutter
veya Node.js gerekmez. Ayrıntılı İngilizce kaynak:
`docs/DEPLOYMENT_ARUVERSE.md` (adımlar) ve
`docs/SERVER_SUPPORT_REQUEST_ARUVERSE.md` (sunucu gereksinimleri).

**Pakette hiçbir şifre veya gizli anahtar yoktur.** Bunlar aşağıdaki
"Gizli değerler" bölümündeki gibi ayrıca, güvenli bir kanaldan verilir.

---

## 1. Paketin içi

| Klasör / dosya | Ne | Sunucuda nereye |
|---|---|---|
| `backend/` | Laravel API + yönetim paneli | `/var/www/aruverse-api` |
| `frontend/build/web/` | Öğrenci web uygulaması (hazır derlenmiş) | `/var/www/aruverse-app` |
| `image-moderation-service/` | İçerik denetimi + arama servisi (Python) | `/opt/aruverse-classifier` |
| `deploy/nginx/production/` | Üç alan adının nginx ayarları | `/etc/nginx/...` |
| `deploy/systemd/` | Arka plan servisleri + zamanlayıcı (cron) | `/etc/systemd/system/`, `/etc/cron.d/` |
| `backend/.env.production.example` | Sunucu ayar şablonu | `/var/www/aruverse-api/.env` olarak doldurulur |
| `RELEASE.txt` | Sürüm bilgisi ve web paketine gömülü Reverb anahtarı | — |

## 2. Sunucudan beklenenler

| | |
|---|---|
| İşletim sistemi | Ubuntu Server 24.04 LTS (Debian 12 de olur) |
| Donanım (tahmini) | 4 vCPU, 8 GB RAM, 80 GB SSD, GPU gerekmez |
| Yazılım | nginx, PHP 8.3-FPM, Composer 2, PostgreSQL 16, Python 3.12, certbot |
| Gelen portlar | 80 ve 443 dışarıya açık; 22 (SSH) BT politikasına göre. 5432, 8080, 8801 dışarıya **kapalı** |
| Giden erişim | `360.arucad.edu.tr`, `aday.arucad.edu.tr`, `academics.arucad.edu.tr`, `smtp.office365.com:587`, `api.groq.com`, `huggingface.co` (ilk açılışta bir kez), Let's Encrypt, `packagist.org` + `getcomposer.org` (Composer), `pypi.org` + `download.pytorch.org` (Python) |
| DNS | `app-aruverse`, `api-aruverse`, `admin-aruverse` `.arucad.edu.tr` → sunucunun IP'si (A kaydı, TTL 300) |

Not: iç ağda **her** `*.arucad.edu.tr` adı şu an 192.168.100.20'ye
çözülüyor. Teslim edilen sunucunun bu adres olup olmadığını BT'ye teyit
ettirin.

## 3. Bilgisayardan sunucuya aktarma (SSH)

Windows'ta PowerShell'den (kullanıcı adı ve IP'yi BT verir):

```powershell
scp .\aruverse-release-XXXX.tar.gz kullanici@SUNUCU_IP:/tmp/
ssh kullanici@SUNUCU_IP
```

Sunucuda paketin bozulmadığını kontrol edin (değer `.sha256` dosyasındakiyle
aynı olmalı), sonra açın:

```bash
sha256sum /tmp/aruverse-release-XXXX.tar.gz
tar -xzf /tmp/aruverse-release-XXXX.tar.gz -C ~
cd ~/aruverse-release-XXXX
```

Aşağıdaki tüm komutlar bu klasörden çalıştırılır.

## 4. İlk kurulum (sırasıyla)

### 4.1 Yazılımlar

```bash
sudo apt update
sudo apt install -y nginx postgresql composer certbot rsync unzip python3-venv \
  php8.3-fpm php8.3-cli php8.3-pgsql php8.3-mbstring php8.3-xml php8.3-curl \
  php8.3-intl php8.3-bcmath php8.3-zip
```

### 4.2 Veritabanı

Şifreyi siz belirleyin, güçlü olsun ve bir yere not edin (`.env` için gerekli):

```bash
sudo -u postgres psql <<'SQL'
CREATE DATABASE aruverse ENCODING 'UTF8';
CREATE ROLE aruverse_app LOGIN PASSWORD 'BURAYA_GUCLU_SIFRE';
GRANT CONNECT ON DATABASE aruverse TO aruverse_app;
\c aruverse
GRANT USAGE, CREATE ON SCHEMA public TO aruverse_app;
SQL
```

### 4.3 API ve yönetim paneli

```bash
sudo mkdir -p /var/www/aruverse-api /var/www/aruverse-app /var/www/certbot
sudo rsync -a backend/ /var/www/aruverse-api/
sudo chown -R www-data:www-data /var/www/aruverse-api
cd /var/www/aruverse-api

# .env, composer'dan ÖNCE ve eksiksiz doldurulur: uygulama her açılışta
# (composer install dahil) ayarları denetler (EnvironmentGuard) ve eksik ya
# da yerel görünen bir değerde durur. Bu yüzden `key:generate` kullanılmaz;
# iki değer aşağıdaki komutlarla üretilip .env'ye yapıştırılır.
sudo -u www-data cp .env.production.example .env
php -r "echo 'base64:'.base64_encode(random_bytes(32)).PHP_EOL;"   # → APP_KEY
openssl rand -hex 20                                               # → REVERB_APP_SECRET
sudo -u www-data nano .env          # bkz. "5. .env doldurma"

sudo -u www-data composer install --no-dev --optimize-autoloader
sudo -u www-data php artisan config:cache
sudo -u www-data php artisan route:cache
sudo -u www-data php artisan view:cache

sudo -u www-data php artisan migrate --force

# Yalnızca gerçek veri seeder'ları. Düz `db:seed` ÇALIŞTIRMAYIN:
# sahte öğrenci hesapları ve demo içerik oluşturur.
for s in CampusCatalogSeeder CrawlSourceSeeder ApplicationQuestionSeeder \
         AiProgrammeAliasSeeder AiCampusAliasSeeder AiEvaluationCaseSeeder; do
  sudo -u www-data php artisan db:seed --class=$s --force
done

sudo -u www-data php artisan storage:link
sudo systemctl reload php8.3-fpm
cd ~/aruverse-release-XXXX
```

### 4.4 İçerik denetimi servisi

`deploy/systemd/aruverse-classifier.service` dosyasının başındaki adımlar:

```bash
sudo mkdir -p /opt/aruverse-classifier
sudo cp -r image-moderation-service/app image-moderation-service/requirements.txt /opt/aruverse-classifier/
sudo python3 -m venv /opt/aruverse-classifier/.venv
sudo /opt/aruverse-classifier/.venv/bin/pip install torch==2.14.0 --index-url https://download.pytorch.org/whl/cpu
sudo /opt/aruverse-classifier/.venv/bin/pip install -r /opt/aruverse-classifier/requirements.txt
sudo chown -R www-data:www-data /opt/aruverse-classifier
```

### 4.5 Arka plan servisleri ve zamanlayıcı

```bash
sudo install -m644 deploy/systemd/aruverse-queue.service      /etc/systemd/system/
sudo install -m644 deploy/systemd/aruverse-reverb.service     /etc/systemd/system/
sudo install -m644 deploy/systemd/aruverse-classifier.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now aruverse-queue aruverse-reverb aruverse-classifier

# Uzantısız kopyalanır: cron, adında nokta olan dosyaları okumaz.
sudo install -m644 deploy/systemd/aruverse.cron /etc/cron.d/aruverse
```

Denetim servisi ilk açılışta model dosyalarını indirir (yaklaşık 1,4 GB,
birkaç dakika). Hazır olduğunu şöyle görürsünüz:
`curl -s http://127.0.0.1:8801/health`.

### 4.6 Web uygulaması

```bash
sudo rsync -a --delete frontend/build/web/ /var/www/aruverse-app/
```

### 4.7 nginx ve SSL sertifikası

DNS kayıtları sunucuyu gösterdikten **sonra** yapılır.
`docs/DEPLOYMENT_ARUVERSE.md` §3 (ayar dosyalarını kopyalama) ve §4
(sertifika) adımlarını sırasıyla uygulayın. Önemli noktalar:

- Her yüklemeden önce `sudo nginx -t` çalıştırın.
- Kurumsal wildcard sertifika ve eşleşen private key, belgede yazılı sabit
  yollara kurulur; key izni `0600 root:root` olmadan nginx açılmaz.
- HSTS'yi **açmayın**; üç adres de HTTPS ile sorunsuz çalıştıktan sonra
  belgedeki gibi kademeli açılır.

### 4.8 Asistan bilgi tabanı (ilk doldurma)

```bash
cd /var/www/aruverse-api
sudo -u www-data php artisan knowledge:crawl
sudo -u www-data php artisan knowledge:extract-facts
sudo -u www-data php artisan knowledge:embed --all
```

Sonrasında zamanlayıcı bunları her gün kendisi çalıştırır.

### 4.9 İlk yönetici hesabı

Kişi önce web uygulamasına `@arucad.edu.tr` adresiyle **bir kez giriş
yapar**; hesap ilk girişte oluşur. Ardından sunucuda:

```bash
cd /var/www/aruverse-api
sudo -u www-data php artisan tinker --execute="App\Models\RoleAssignment::updateOrCreate(['email' => 'ad.soyad@arucad.edu.tr'], ['role' => 'superAdmin', 'assigned_by' => 'deploy', 'assigned_at' => now()]);"
```

Diğer yetkiler bundan sonra panelden verilir.

### 4.10 Kontrol

`docs/DEPLOYMENT_ARUVERSE.md` §7'deki komutlar. En azından:

```bash
curl -s  https://api-aruverse.arucad.edu.tr/api/v1/health   # "status": "ok", "database": "ok"
curl -sI https://app-aruverse.arucad.edu.tr                 # 200
curl -sI https://admin-aruverse.arucad.edu.tr/admin/login   # 200
curl -so /dev/null -w '%{http_code}\n' https://api-aruverse.arucad.edu.tr/admin   # 404 (bilerek)
systemctl status aruverse-queue aruverse-reverb aruverse-classifier
```

## 5. `.env` doldurma

Şablon (`.env.production.example`) çoğu değeri hazır içerir. Doldurulması
gerekenler:

| Anahtar | Değer |
|---|---|
| `APP_KEY` | 4.3'teki `php -r ...` çıktısı (`base64:` ile başlar). Sonradan **değiştirilmez**: değişirse oturumlar ve şifreli veriler okunamaz |
| `DB_HOST` | `127.0.0.1` (veritabanı aynı sunucudaysa) |
| `DB_PASSWORD` | 4.2'de belirlenen şifre |
| `REVERB_APP_ID` | Herhangi bir sayı, örn. `100001` |
| `REVERB_APP_KEY` | `RELEASE.txt`'deki değerin **aynısı** (web paketi bununla derlendi; farklı olursa web'de anlık sohbet çalışmaz) |
| `REVERB_APP_SECRET` | 4.3'teki `openssl rand -hex 20` çıktısı |
| `MAIL_PASSWORD` | Gizli değer, aşağıya bakın. **Zorunlu**: boşken uygulama hiç açılmaz, `composer install` bile hata verir. Kurulumdan önce BT'den alınmalı |
| `GROQ_API_KEY`, `CAMPUS_DIRECTORY_API_KEY` | Gizli değer, aşağıya bakın |
| `ENTRA_TENANT_ID`, `ENTRA_CLIENT_ID` | BT'den; boş kalırsa Microsoft ile giriş kapalı olur |
| `SENTRY_DSN`, `FIREBASE_*`, `ROUTING_BASE_URL` | İsteğe bağlı; boş kalırsa o özellik "yapılandırılmadı" olarak kapalı kalır |

## 6. Gizli değerler (pakette yok)

Bunlar e-posta veya mesajla düz metin olarak gönderilmez; şifre yöneticisi
ya da yüz yüze verilir ve doğrudan sunucudaki `.env`'ye yazılır:

- `GROQ_API_KEY`: proje ekibinde
- `CAMPUS_DIRECTORY_API_KEY`: proje ekibinde
- `MAIL_PASSWORD`: `support@arucad.edu.tr` kutusunun SMTP şifresi (BT; kutuda SMTP AUTH açık olmalı, MFA varsa uygulama şifresi gerekir)
- Veritabanı şifresi: kurulumu yapan kişi belirler

## 7. Karar bekleyen konular

| Konu | Şu anki durum | Karar |
|---|---|---|
| Asistan Groq'u kullansın mı? | `AI_ALLOW_EXTERNAL_PROVIDERS=false`: öğrenci soruları dışarı gitmez, asistan yalnızca kampüs kaynaklarından cevap verir | `true` yapılırsa genel sorular Groq'a gider (kişisel veri içeren sorular ikinci anahtar `false` kaldıkça gitmez). Bu bir gizlilik kararıdır |
| Yönetici paneli için çok aşamalı doğrulama | Panelde ayar var ama **uygulanmıyor** | Önerilen: Entra Conditional Access ile MFA |
| Veritabanı yedeği | **Kurulu değil** | Günlük `pg_dump`, 14 gün saklama, başka makinede; her `migrate` öncesi elle yedek |
| Panel için IP kısıtı | `admin-aruverse.conf` içinde kapalı | BT ofis/VPN IP aralıklarını verirse açılır |

## 8. Sonraki sürümleri kurma

Yeni paketi aynı şekilde `/tmp`'ye kopyalayıp açtıktan sonra:

```bash
sudo -u postgres pg_dump aruverse > ~/aruverse-$(date +%F).sql   # önce yedek
sudo rsync -a --delete --exclude=.env --exclude=storage/ --exclude=vendor/ \
  --exclude=public/storage backend/ /var/www/aruverse-api/
sudo chown -R www-data:www-data /var/www/aruverse-api
cd /var/www/aruverse-api
sudo -u www-data composer install --no-dev --optimize-autoloader
sudo -u www-data php artisan config:cache
sudo -u www-data php artisan route:cache
sudo -u www-data php artisan view:cache
sudo -u www-data php artisan migrate --force
sudo -u www-data php artisan queue:restart
sudo systemctl reload php8.3-fpm
sudo systemctl restart aruverse-reverb aruverse-classifier
cd - && sudo rsync -a --delete frontend/build/web/ /var/www/aruverse-app/
```

Geri alma: `docs/DEPLOYMENT_ARUVERSE.md` §8.

## 9. Ne denendi, ne denenmedi

**Denendi**: paketin kendisi, boş bir PostgreSQL veritabanı ve bu
şablondan doldurulmuş üretim `.env`'si ile, Windows'taki geliştirme
makinesinde (PHP 8.5; sunucuda Ubuntu + PHP 8.3 olacak). 4.3'teki
`composer install`, üç önbellek komutu, tüm migration'lar (131), altı
seeder, 4.9'daki yönetici komutu ve zamanlanmış görev listesi hatasız
çalıştı. Resim/metin denetiminin açık olduğu doğrulandı.

**Denenmedi**; hiçbiri gerçek sunucuda çalıştırılmadı:

- nginx ayarları hiç `nginx -t` ile denenmedi (geliştirme makinesinde nginx
  yok). İlk denemede düzeltme gerekirse bu beklenen bir durumdur.
- `deploy/systemd/` dosyaları ve bu belgedeki komutlar Linux'ta
  çalıştırılmadı; Ubuntu 24.04 varsayımıyla yazıldı.
- DNS, SSL ve gerçek SMTP/Groq/Entra bağlantıları ancak sunucuda, gerçek
  değerlerle denenebilir.
