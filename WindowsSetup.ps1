<#
.SYNOPSIS
    Windows Kurulum Sonrasi Optimizasyon Script'i
.DESCRIPTION
    Windows kurulumu sonrasinda gereksiz uygulamalari kaldirir,
    gizlilik/performans ayarlarini yapar ve sistemi optimize eder.
.NOTES
    Yonetici olarak calistirilmalidir. Otomatik yukseltme yapar.
#>

# ============================================================
# OTOMATIK ADMIN YUKSELTME
# ============================================================

$CurrentUser = [Security.Principal.WindowsIdentity]::GetCurrent()
$Principal = New-Object Security.Principal.WindowsPrincipal($CurrentUser)
if (-not $Principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host ""
    Write-Host (T "  [!] Yonetici izni gerekiyor, yukseltiliyor...") -ForegroundColor Yellow
    Write-Host ""

    # Hangi PowerShell calisiyorsa onu kullan (pwsh veya powershell)
    $PsExe = if ($PSVersionTable.PSEdition -eq "Core") { "pwsh.exe" } else { "powershell.exe" }

    try {
        Start-Process $PsExe -ArgumentList "-ExecutionPolicy Bypass -File `"$PSCommandPath`"" -Verb RunAs
    }
    catch {
        Write-Host (T "  [-] Yonetici izni alinamadi!") -ForegroundColor Red
        pause
    }
    exit
}


# ============================================================
# DIL SECIMI
# ============================================================
$Global:CurrentLanguage = "EN"

function Select-Language {
    Write-Host ""
    Write-Host (T "  Select Language / Dil Secimi:") -ForegroundColor Cyan
    Write-Host (T "  [1] English (Default)") -ForegroundColor White
    Write-Host (T "  [2] Turkce") -ForegroundColor White
    Write-Host ""
    $LangChoice = Read-Host (T "  Choice / Secim")
    if ($LangChoice -eq "2") {
        $Global:CurrentLanguage = "TR"
    } else {
        $Global:CurrentLanguage = "EN"
    }
}

$Global:LangDict = @{
    'Hizli Baslatma (Fast Startup) Kapatma' = 'Disable Fast Startup (Hiberboot)'
    'Windows 11 Gorev Cubugunu Sola Hizalama' = 'Align Windows 11 Taskbar to Left'
    'Microsoft Edge Arka Plan Calismasini Engelleme' = 'Prevent Microsoft Edge Background Running'
    'Telemetri Gorev Zamanlayicilarini (Task Scheduler) Temizleme' = 'Clean Telemetry Task Scheduler Jobs'
    'Tarayicilar' = 'Browsers'
    'Medya' = 'Media'
    'Arsiv & Dosya' = 'Archive & File'
    'Gelistirici Araclari' = 'Developer Tools'
    'Iletisim' = 'Communication'
    'Guvenlik' = 'Security'
    'Yardimci Araclar' = 'Utilities'
    'Runtime & Framework' = 'Runtime & Framework'
    'Oyun Platformlari' = 'Gaming Platforms'
    'Cortana' = 'Cortana'
    'Bing Haberler' = 'Bing News'
    'Bing Hava Durumu' = 'Bing Weather'
    'Bing Finans' = 'Bing Finance'
    'Bing Spor' = 'Bing Sports'
    'Yardim Al' = 'Get Help'
    'Ipuclari (Tips)' = 'Tips'
    'Geri Bildirim Hub''i' = 'Feedback Hub'
    'Kisiler' = 'People'
    'Haritalar' = 'Maps'
    'Power Automate' = 'Power Automate'
    'Groove Muzik' = 'Groove Music'
    'Filmler & TV' = 'Movies & TV'
    '3D Viewer' = '3D Viewer'
    'Solitaire' = 'Solitaire'
    'Mixed Reality' = 'Mixed Reality'
    'Clipchamp' = 'Clipchamp'
    'Skype' = 'Skype'
    'Teams (Consumer)' = 'Teams (Consumer)'
    'Telefonunuz (Phone Link)' = 'Phone Link'
    'Mail & Takvim' = 'Mail & Calendar'
    'Outlook (Yeni)' = 'Outlook (New)'
    'OneNote (Store)' = 'OneNote (Store)'
    'Microsoft To Do' = 'Microsoft To Do'
    'Sticky Notes' = 'Sticky Notes'
    'Alarlar & Saat' = 'Alarms & Clock'
    'Xbox Uygulamasi' = 'Xbox App'
    'Xbox Game Overlay' = 'Xbox Game Overlay'
    'Xbox Game Bar' = 'Xbox Game Bar'
    'Xbox Identity' = 'Xbox Identity'
    'Xbox Speech' = 'Xbox Speech'
    'Xbox TCUI' = 'Xbox TCUI'
    'Spotify (on yuklu)' = 'Spotify (pre-installed)'
    'Disney+' = 'Disney+'
    'TikTok' = 'TikTok'
    'WhatsApp (on yuklu)' = 'WhatsApp (pre-installed)'
    'Facebook' = 'Facebook'
    'Instagram' = 'Instagram'
    'Prime Video' = 'Prime Video'
    'Candy Crush Saga' = 'Candy Crush Saga'
    'Candy Crush Soda' = 'Candy Crush Soda'
    'Roblox' = 'Roblox'
    'Dragon Mania' = 'Dragon Mania'
    'March of Empires' = 'March of Empires'
    'Fitbit' = 'Fitbit'
    'Netflix' = 'Netflix'
    'Pandora' = 'Pandora'
    'Duolingo' = 'Duolingo'
    'LinkedIn' = 'LinkedIn'
    'Kullanici: $env:USERNAME' = 'User: $env:USERNAME'
    'BOLUM 4: WINDOWS AYARLARI & KISISELLESTIRME' = 'SECTION 4: WINDOWS SETTINGS & CUSTOMIZATION'
    '  1. Microsoft Store''u acin' = '  1. Open Microsoft Store'
    'Geri yukleme noktasi olusturulamadi: $_' = 'Failed to create restore point: $_'
    'Visual Studio Code' = 'Visual Studio Code'
    '$($Cat.Name) kategorisi atlandi.' = 'Category $($Cat.Name) skipped.'
    'SISTEM GERI YUKLEME NOKTASI OLUSTURMA' = 'CREATE SYSTEM RESTORE POINT'
    'Windows Media Player Ag Servisi devre disi birak' = 'Disable Windows Media Player Network Sharing Service'
    'DNS degistirilmedi.' = 'DNS not changed.'
    'Bitwarden' = 'Bitwarden'
    'Aktivite gecmisi kapatma' = 'Disable Activity History'
    'NumLock acik baslatma' = 'Start with NumLock enabled'
    'Git' = 'Git'
    'Cop kutusu bosaltilamadi veya zaten bos.' = 'Recycle Bin could not be emptied or is already empty.'
    'Bilgisayar yeniden baslatiliyor...' = 'Restarting computer...'
    '    [$($Item.Num)] $($Item.Name)' = '    [$($Item.Num)] $($Item.Name)'
    'Tani verileri minimuma cekme' = 'Set Diagnostic Data to Minimum'
    'BOLUM 3: PERFORMANS OPTIMIZASYONU' = 'SECTION 3: PERFORMANCE OPTIMIZATION'
    'Guc plani High/Ultimate Performance yapma' = 'Set Power Plan to High/Ultimate Performance'
    'Windows Update onbellegi temizlendi.' = 'Windows Update cache cleaned.'
    'Microsoft Gereksiz Uygulamalar' = 'Microsoft Unnecessary Apps'
    'VC++ 2015-2022 Redist' = 'VC++ 2015-2022 Redist'
    '  |  [Q] Cikis                            |' = '  |  [Q] Exit                             |'
    'DiagTrack (Telemetri) devre disi birak' = 'Disable DiagTrack (Telemetry)'
    '  |  [3] Performans Optimizasyonu                |' = '  |  [3] Performance Optimization                |'
    '7-Zip' = '7-Zip'
    '  |  [Q] Cikis                                   |' = '  |  [Q] Exit                                    |'
    '    [Q] Geri don' = '    [Q] Go back'
    '  [T] Tumunu uygula  [S] Sec (1,3,5)  [A] Atla' = '  [T] Apply All  [S] Select (1,3,5)  [A] Skip'
    '  [4] Degistirme' = '  [4] Do Not Change'
    '  [!] $Message' = '  [!] $Message'
    'Goruntusel efektleri performans moduna alma' = 'Set Visual Effects to Performance Mode'
    'DirectX Runtime' = 'DirectX Runtime'
    '  Geri yuklenecek noktayi secin' = '  Select restore point'
    '  (Her bolum baslangicinda onay sorulacak)' = '  (Confirmation will be asked before each section)'
    'Delivery Optimization temizlendi (alternatif yontem).' = 'Delivery Optimization cleaned (alternative method).'
    '$Title' = '$Title'
    '  [A] Atla (hicbirini kaldirma)' = '  [A] Skip (remove none)'
    'WSearch manuel yapildi.' = 'WSearch set to manual.'
    'Thumbnail cache temizlendi.' = 'Thumbnail cache cleaned.'
    '  [-] Yonetici izni alinamadi!' = '  [-] Administrator permission not obtained!'
    'Uzak Registry devre disi birak' = 'Disable Remote Registry'
    '  Log dosyasi: $LogFile' = '  Log file: $LogFile'
    'Guc plani ayarlanamadi: $_' = 'Failed to set power plan: $_'
    'Kamera/mikrofon varsayilan erisimi kapatma' = 'Disable default camera/microphone access'
    'OneDrive kaldiriliyor...' = 'Removing OneDrive...'
    'winget bulunamadi! Microsoft Store''dan ''App Installer'' yukleyin.' = 'winget not found! Install ''App Installer'' from Microsoft Store.'
    'TrkWks devre disi.' = 'TrkWks disabled.'
    'WindowsSetup Script v$ScriptVersion baslatildi.' = 'WindowsSetup Script v$ScriptVersion started.'
    'Distributed Link Tracking Client devre disi birak' = 'Disable Distributed Link Tracking Client'
    'Perakende Demo Servisi devre disi birak' = 'Disable Retail Demo Service'
    '  DNS Saglayici Secin:' = '  Select DNS Provider:'
    'Geri yukleme noktasina donuluyor: #$($SelectedRp.SequenceNumber)' = 'Restoring to point: #$($SelectedRp.SequenceNumber)'
    'Bilgisayar yeniden baslatilsin mi?' = 'Do you want to restart the computer?'
    'DiagTrack devre disi.' = 'DiagTrack disabled.'
    '  [T] Tumunu uygula' = '  [T] Apply All'
    'Windows Update onbellegi temizlenemedi: $_' = 'Cannot clean Windows Update cache: $_'
    '3. Parti On Yuklu Uygulamalar' = '3rd Party Pre-installed Apps'
    'WAP Push Message Routing devre disi birak' = 'Disable WAP Push Message Routing'
    '  [!] PowerShell''i sag tiklayip ''Yonetici olarak calistir'' secin.' = '  [!] Right-click PowerShell and run as Administrator.'
    'Windows Insider Servisi devre disi birak' = 'Disable Windows Insider Service'
    'Bloatware temizligi tamamlandi: $TotalRemoved kaldirildi, $TotalSkipped atlandi.' = 'Bloatware removal complete: $TotalRemoved removed, $TotalSkipped skipped.'
    '  [T] Tumunu uygula  [S] Sec (1,3)  [A] Atla' = '  [T] Apply All  [S] Select (1,3)  [A] Skip'
    'Dosya uzantilari gosterme' = 'Show file extensions'
    '  |  [$Key] $CName' = '  |  [$Key] $CName'
    '  2. ''App Installer'' aratip yukleyin' = '  2. Search for ''App Installer'' and install'
    'OneDrive kaldirildi.' = 'OneDrive removed.'
    '    [$($i+1)] #$($Rp.SequenceNumber) - $($Rp.Description) ($DateStr)' = '    [$($i+1)] #$($Rp.SequenceNumber) - $($Rp.Description) ($DateStr)'
    'Medya & Eglence' = 'Media & Entertainment'
    'Nagle Algorithm devre disi birakildi.' = 'Nagle Algorithm disabled.'
    'BOLUM 2: GIZLILIK AYARLARI' = 'SECTION 2: PRIVACY SETTINGS'
    '  Yuklenecek uygulamalari secin (virgul ile ayirin, ornek: 1,3)' = '  Select apps to install (comma separated, e.g., 1,3)'
    'Online konusma tanima kapatma' = 'Disable Online Speech Recognition'
    '  [$($App.Key)] $($App.Name)' = '  [$($App.Key)] $($App.Name)'
    'PowerToys' = 'PowerToys'
    'Bakim ve temizlik atlandi.' = 'Maintenance and cleanup skipped.'
    '  [!] Bu script yonetici olarak calistirilmalidir!' = '  [!] This script must be run as Administrator!'
    '$($Adapter.Name) icin DNS ayarlandi: $PrimaryDns, $SecondaryDns' = 'DNS set for $($Adapter.Name): $PrimaryDns, $SecondaryDns'
    '  [T] Tumunu Yukle' = '  [T] Install All'
    '$($App.Name) basariyla yuklendi.' = '$($App.Name) successfully installed.'
    'SysMain (Superfetch) manuel yap' = 'Set SysMain (Superfetch) to Manual'
    'High Performance ayarlandi.' = 'High Performance enabled.'
    'Windows ayarlari ve kisisellestirme tamamlandi.' = 'Windows settings and customization completed.'
    'Clipboard gecmisi & bulut senkronizasyonu kapatma' = 'Disable Clipboard History & Cloud Sync'
    '  |       WINDOWS KURULUM SONRASI OPTIMIZASYON           |' = '  |       WINDOWS POST-INSTALLATION OPTIMIZATION         |'
    'WinRAR' = 'WinRAR'
    '  [T] Tumunu kaldir' = '  [T] Remove All'
    '  [2] Google (8.8.8.8)' = '  [2] Google (8.8.8.8)'
    '$($App.Desc) kaldirilamadi: $_' = '$($App.Desc) could not be removed: $_'
    'Delivery Optimization temizlendi.' = 'Delivery Optimization cleaned.'
    '  |      UYGULAMA YUKLEME MENUSU         |' = '  |      APPLICATION INSTALLATION MENU   |'
    'Konum Servisi devre disi.' = 'Location Service disabled.'
    'Cop kutusu bosaltildi.' = 'Recycle Bin emptied.'
    'Otomatik proxy algilama kapatma' = 'Disable automatic proxy detection'
    '  |                    v$ScriptVersion                           |' = '  |                    v$ScriptVersion                           |'
    'Notepad++' = 'Notepad++'
    'qBittorrent' = 'qBittorrent'
    'Hicbir geri yukleme noktasi bulunamadi.' = 'No restore points found.'
    'Network Throttling Index optimize etme' = 'Optimize Network Throttling Index'
    '  | Temizlik | Uygulama Yukleme                          |' = '  | Cleanup | Application Installation                   |'
    'El yazisi & yazma telemetrisi kapatma' = 'Disable Handwriting & Typing Telemetry'
    'Ag ve DNS optimizasyonu tamamlandi.' = 'Network and DNS optimization completed.'
    'NTFS son erisim zaman damgasi kapatma' = 'Disable NTFS Last Access Timestamp'
    'RemoteRegistry devre disi.' = 'RemoteRegistry disabled.'
    '  Kaldirilacak numaralari girin (virgul ile, ornek: 1,3,5)' = '  Enter numbers to remove (comma separated, e.g., 1,3,5)'
    'Gorev cubugu duzenleme (Search ikon, Widgets/Chat/TaskView/Copilot kapat)' = 'Taskbar Customization (Hide Search/Widgets/Chat/TaskView/Copilot)'
    '  Numaralari girin (ornek: 1,3,5)' = '  Enter numbers (e.g., 1,3,5)'
    'CPU-Z' = 'CPU-Z'
    '  |  [7] Bakim & Temizlik                        |' = '  |  [7] Maintenance & Cleanup                   |'
    'Discord' = 'Discord'
    '  --- $($Cat.Name) ---' = '  --- $($Cat.Name) ---'
    '  Uygulanacak numaralari girin (ornek: 1,3,5)' = '  Enter numbers to apply (e.g., 1,3,5)'
    'DNS Degistirme (Cloudflare, Google, Quad9)' = 'Change DNS (Cloudflare, Google, Quad9)'
    'Telegram Desktop' = 'Telegram Desktop'
    '$($App.Name) yukleniyor...' = 'Installing $($App.Name)...'
    '  |  [1] Bloatware Kaldirma                      |' = '  |  [1] Bloatware Removal                       |'
    'Windows ayarlari atlandi.' = 'Windows settings skipped.'
    'Bu kategoride yuklu uygulama yok, atlaniyor.' = 'No installed apps in this category, skipping.'
    'WMPNetworkSvc devre disi.' = 'WMPNetworkSvc disabled.'
    'Windows Terminal' = 'Windows Terminal'
    'Uretkenlik' = 'Productivity'
    '  |  [2] Gizlilik Ayarlari                       |' = '  |  [2] Privacy Settings                        |'
    'Xbox & Oyun' = 'Xbox & Gaming'
    '  TUM ISLEMLER TAMAMLANDI!' = '  ALL OPERATIONS COMPLETED!'
    'Bu geri yukleme noktasina donulsun mu? (Bilgisayar yeniden baslatilacak)' = 'Restore to this point? (Computer will restart)'
    'Mozilla Firefox' = 'Mozilla Firefox'
    'Arka plan uygulamalarini kapatma' = 'Disable background applications'
    'Iletisim Uygulamalari' = 'Communication Apps'
    'Windows Update onbellegini temizleme' = 'Clear Windows Update cache'
    '  | Bloatware | Gizlilik | Performans | Servis | Ag      |' = '  | Bloatware | Privacy | Performance | Services | Network |'
    'BOLUM 6: AG & DNS OPTIMIZASYONU' = 'SECTION 6: NETWORK & DNS OPTIMIZATION'
    'SysMain manuel yapildi.' = 'SysMain set to manual.'
    'Script tamamlandi.' = 'Script complete.'
    'BOLUM 7: BAKIM & TEMIZLIK' = 'SECTION 7: MAINTENANCE & CLEANUP'
    'Gizlilik ayarlari atlandi.' = 'Privacy settings skipped.'
    '  |  [4] Windows Ayarlari & Kisisellestirme      |' = '  |  [4] Windows Settings & Customization        |'
    '$($App.Desc) ($($App.Id)) kaldirildi.' = '$($App.Desc) ($($App.Id)) removed.'
    'Game Mode ve Game Bar kapatma' = 'Disable Game Mode and Game Bar'
    'Gereksiz startup uygulamalarini kapatma' = 'Disable unnecessary startup apps'
    '  Gorusuruz!' = '  Goodbye!'
    'winget bulundu, uygulama yukleme baslatiliyor...' = 'winget found, starting app installation...'
    '  Kategori secin' = '  Select Category'
    'Opera GX' = 'Opera GX'
    '    [$($j+1)] $($InstalledApps[$j].Desc)' = '    [$($j+1)] $($InstalledApps[$j].Desc)'
    '$($App.Name) yuklenemedi. (Kod: $LASTEXITCODE)' = '$($App.Name) failed to install. (Code: $LASTEXITCODE)'
    '  [?] $Message (E/H)' = '  [?] $Message (Y/N)'
    'Start menusu Bing arama kapatma' = 'Disable Start menu Bing Search'
    'Gecersiz secim, kategori atlandi.' = 'Invalid selection, category skipped.'
    'TreeSize Free' = 'TreeSize Free'
    '  Tum bolumler sirasiyla calistirilacak...' = '  All sections will run sequentially...'
    'foobar2000' = 'foobar2000'
    'Isletim Sistemi: $(Get-CimInstance Win32_OperatingSystem | Select-Object -ExpandProperty Caption)' = 'OS: $(Get-CimInstance Win32_OperatingSystem | Select-Object -ExpandProperty Caption)'
    '$Path temizlendi ($Count oge).' = '$Path cleaned ($Count items).'
    '$($Item.Name) uygulanıyor...' = 'Applying $($Item.Name)...'
    'Python 3' = 'Python 3'
    '  |  [8] Uygulama Yukleme (winget)               |' = '  |  [8] Application Installation (winget)       |'
    '  |              ANA MENU                        |' = '  |              MAIN MENU                       |'
    'Gecici dosyalari temizleme (Temp, Prefetch)' = 'Clean temporary files (Temp, Prefetch)'
    'BOLUM 5: SERVIS YONETIMI' = 'SECTION 5: SERVICE MANAGEMENT'
    '  [S] Sec (virgul ile, ornek: 1,3,5)' = '  [S] Select (comma separated, e.g., 1,3,5)'
    '  --- $($CatNames[$Key]) ---' = '  --- $($CatNames[$Key]) ---'
    'Nagle Algorithm devre disi birakma (oyun gecikmesini dusurur)' = 'Disable Nagle Algorithm (lowers game latency)'
    'Windows 11 eski sag tik menusunu geri getirme' = 'Restore Windows 11 legacy context menu'
    'Everything Search' = 'Everything Search'
    'Steam' = 'Steam'
    'MapsBroker devre disi.' = 'MapsBroker disabled.'
    'NTFS LastAccess ayarlanamadi.' = 'Failed to configure NTFS LastAccess.'
    'Uygulama yukleme tamamlandi.' = 'Application installation completed.'
    'Malwarebytes' = 'Malwarebytes'
    'Faks Servisi devre disi birak' = 'Disable Fax Service'
    '  Secilen: #$($SelectedRp.SequenceNumber) - $($SelectedRp.Description)' = '  Selected: #$($SelectedRp.SequenceNumber) - $($SelectedRp.Description)'
    'Registry ayarlanamadi: $Path\$Name - $_' = 'Failed to set Registry: $Path\$Name - $_'
    '  Seciminiz' = '  Your Choice'
    '  [A] Atla' = '  [A] Skip'
    'Gecersiz secim, DNS degistirilmedi.' = 'Invalid choice, DNS not changed.'
    'Thumbnail cache temizleme' = 'Clear Thumbnail cache'
    '  |  [A] Tum Kategorileri Goster          |' = '  |  [A] Show All Categories              |'
    'Bakim ve temizlik islemleri tamamlandi.' = 'Maintenance and cleanup completed.'
    'VLC Media Player' = 'VLC Media Player'
    '  [G] Geri' = '  [G] Back'
    'Google Chrome' = 'Google Chrome'
    '  |  [G] Geri Yukleme Noktasina Don               |' = '  |  [G] Restore from Restore Point               |'
    'Windows Insider Servisi devre disi.' = 'Windows Insider Service disabled.'
    'Ag optimizasyonu atlandi.' = 'Network optimization skipped.'
    'Gizlilik ayarlari tamamlandi.' = 'Privacy settings completed.'
    'Servis yonetimi tamamlandi.' = 'Service management completed.'
    '.NET Desktop Runtime 8' = '.NET Desktop Runtime 8'
    'ShareX (Ekran Goruntusu)' = 'ShareX (Screenshot)'
    'Registry ayarlandi: $Path\$Name = $Value' = 'Registry set: $Path\$Name = $Value'
    '  Numaralari girin (ornek: 1,3)' = '  Enter numbers (e.g., 1,3)'
    'Node.js LTS' = 'Node.js LTS'
    'Gereksiz bildirimler & otomatik uygulama yukleme kapatma' = 'Disable unnecessary notifications & auto app install'
    'BOLUM 1: BLOATWARE KALDIRMA' = 'SECTION 1: BLOATWARE REMOVAL'
    'Ultimate Performance ayarlandi.' = 'Ultimate Performance enabled.'
    '  [!] Yonetici izni gerekiyor, yukseltiliyor...' = '  [!] Administrator permission required, elevating...'
    'Geri yukleme noktalari alinamadi: $_' = 'Failed to get restore points: $_'
    'Performans optimizasyonu atlandi.' = 'Performance optimization skipped.'
    'Tailored Experiences & Wi-Fi Sense kapatma' = 'Disable Tailored Experiences & Wi-Fi Sense'
    'Sistem geri yukleme noktasi olusturuldu.' = 'System restore point created.'
    'Harita Indirme Yoneticisi devre disi birak' = 'Disable Maps Download Manager'
    'EA App' = 'EA App'
    'Performans optimizasyonu tamamlandi.' = 'Performance optimization completed.'
    'BOLUM 8: UYGULAMA YUKLEME (WINGET)' = 'SECTION 8: APPLICATION INSTALLATION (WINGET)'
    'Servis yonetimi atlandi.' = 'Service management skipped.'
    '  Mevcut Geri Yukleme Noktalari:' = '  Available Restore Points:'
    'Fax devre disi.' = 'Fax disabled.'
    '    [$($App.Key)] $($App.Name)' = '    [$($App.Key)] $($App.Name)'
    '  [+] $Message' = '  [+] $Message'
    'Delivery Optimization dosyalarini temizleme' = 'Clear Delivery Optimization files'
    '  [*] $Message' = '  [*] $Message'
    'Gecersiz secim, atlandi.' = 'Invalid choice, skipped.'
    '$($App.Name) yuklenirken hata: $_' = 'Error installing $($App.Name): $_'
    'Kilit ekrani reklamlari kapatma' = 'Disable Lock screen ads'
    'Spotify' = 'Spotify'
    'Konum Servisi devre disi birak' = 'Disable Location Service'
    'Cop kutusunu bosaltma' = 'Empty Recycle Bin'
    'Startup''tan kaldirildi: $App' = 'Removed from startup: $App'
    'Start menusu onerileri kapatma' = 'Disable Start menu recommendations'
    'Reklam kimligi devre disi birakma' = 'Disable Advertising ID'
    '  --- $($CatNames[$CatChoice]) ---' = '  --- $($CatNames[$CatChoice]) ---'
    'WAP Push devre disi.' = 'WAP Push disabled.'
    'RetailDemo devre disi.' = 'Retail Demo disabled.'
    'Geri yukleme iptal edildi.' = 'Restore cancelled.'
    '  winget yuklemek icin:' = '  To install winget:'
    'NTFS LastAccess kapatildi.' = 'NTFS LastAccess disabled.'
    '  [-] $Message' = '  [-] $Message'
    '  Gecersiz secim!' = '  Invalid Choice!'
    'Epic Games Launcher' = 'Epic Games Launcher'
    'Telemetri kapatma' = 'Disable Telemetry'
    'DNS ayarlanamadi: $_' = 'Failed to set DNS: $_'
    'OneDrive kaldirma hatasi: $_' = 'Failed to remove OneDrive: $_'
    'Windows Search Indexer manuel yap' = 'Set Windows Search Indexer to Manual'
    '  |  [6] Ag & DNS Optimizasyonu                  |' = '  |  [6] Network & DNS Optimization              |'
    '  $Title' = '  $Title'
    'Konum izleme kapatma' = 'Disable Location Tracking'
    '  |  [R] Bilgisayari Yeniden Baslat               |' = '  |  [R] Restart Computer                         |'
    '$($App.Name) zaten yuklu.' = '$($App.Name) is already installed.'
    'Karanlik mod aktif etme' = 'Enable Dark Mode'
    'OneDrive''i sistemden tamamen kaldirma' = 'Remove OneDrive from system completely'
    '  [3] Quad9 (9.9.9.9)' = '  [3] Quad9 (9.9.9.9)'
    'Zoom' = 'Zoom'
    '  |  [5] Servis Yonetimi                         |' = '  |  [5] Service Management                      |'
    '  [1] Cloudflare (1.1.1.1)' = '  [1] Cloudflare (1.1.1.1)'
    '  |  [A] TUMUNU CALISTIR (her biri onay sorar)   |' = '  |  [A] RUN ALL (asks for confirmation)         |'
    'GERI YUKLEME NOKTASINA DON' = 'RESTORE FROM RESTORE POINT'
    'Brave Browser' = 'Brave Browser'
    'Gizli dosyalari gosterme' = 'Show hidden files'
    '  |  [A] Tumunu Uygula          |' = '  |  [A] Apply All                        |'
}


function T {
    param([string]$Key)
    if ($Global:CurrentLanguage -eq "EN" -and $Global:LangDict.ContainsKey($Key) -and $Global:LangDict[$Key] -ne "") {
        return $Global:LangDict[$Key]
    }
    return $Key
}

# ============================================================
# YAPILANDIRMA & GLOBAL DEGISKENLER
# ============================================================

Select-Language
$ErrorActionPreference = "SilentlyContinue"
$ScriptVersion = "1.0.0"
$LogFile = "$PSScriptRoot\WindowsSetup_Log_$(Get-Date -Format 'yyyyMMdd_HHmmss').txt"
$Separator = "=" * 60

# ============================================================
# YARDIMCI FONKSIYONLAR
# ============================================================

function Write-Log {
    param(
        [string]$Message,
        [ValidateSet("INFO", "SUCCESS", "WARNING", "ERROR")]
        [string]$Level = "INFO"
    )
    $Timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $LogEntry = "[$Timestamp] [$Level] $Message"
    Add-Content -Path $LogFile -Value $LogEntry

    switch ($Level) {
        "INFO"    { Write-Host (T "  [*] $Message") -ForegroundColor Cyan; break }
        "SUCCESS" { Write-Host (T "  [+] $Message") -ForegroundColor Green; break }
        "WARNING" { Write-Host (T "  [!] $Message") -ForegroundColor Yellow; break }
        "ERROR"   { Write-Host (T "  [-] $Message") -ForegroundColor Red; break }
    }
}

function Write-SectionHeader {
    param([string]$Title)
    Write-Host ""
    Write-Host $Separator -ForegroundColor DarkCyan
    Write-Host (T "  $Title") -ForegroundColor White -BackgroundColor DarkBlue
    Write-Host $Separator -ForegroundColor DarkCyan
    Write-Host ""
    Write-Log (T "$Title") "INFO"
}

function Write-Banner {
    Write-Host ""
    Write-Host "  +------------------------------------------------------+" -ForegroundColor Cyan
    Write-Host (T "  |       WINDOWS KURULUM SONRASI OPTIMIZASYON           |") -ForegroundColor Cyan
    Write-Host (T "  |                    v$ScriptVersion                           |") -ForegroundColor Cyan
    Write-Host "  +------------------------------------------------------+" -ForegroundColor Cyan
    Write-Host (T "  | Bloatware | Gizlilik | Performans | Servis | Ag      |") -ForegroundColor Cyan
    Write-Host (T "  | Temizlik | Uygulama Yukleme                          |") -ForegroundColor Cyan
    Write-Host "  +------------------------------------------------------+" -ForegroundColor Cyan
    Write-Host ""
}

function Set-RegistryValue {
    param(
        [string]$Path,
        [string]$Name,
        [object]$Value,
        [string]$Type = "DWord"
    )
    try {
        if (!(Test-Path $Path)) {
            New-Item -Path $Path -Force | Out-Null
        }
        Set-ItemProperty -Path $Path -Name $Name -Value $Value -Type $Type -Force
        Write-Log (T "Registry ayarlandi: $Path\$Name = $Value") "SUCCESS"
    }
    catch {
        Write-Log (T "Registry ayarlanamadi: $Path\$Name - $_") "ERROR"
    }
}

function Confirm-Action {
    param([string]$Message)
    $Response = Read-Host (T "  [?] $Message (E/H)")
    return ($Response -eq "E" -or $Response -eq "e" -or $Response -eq "Y" -or $Response -eq "y")
}

# ============================================================
# ADMIN KONTROLU
# ============================================================

function Test-AdminPrivileges {
    $CurrentUser = [Security.Principal.WindowsIdentity]::GetCurrent()
    $Principal = New-Object Security.Principal.WindowsPrincipal($CurrentUser)
    if (-not $Principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        Write-Host ""
        Write-Host (T "  [!] Bu script yonetici olarak calistirilmalidir!") -ForegroundColor Red
        Write-Host (T "  [!] PowerShell'i sag tiklayip 'Yonetici olarak calistir' secin.") -ForegroundColor Red
        Write-Host ""
        pause
        exit 1
    }
}

# ============================================================
# BOLUM 0: SISTEM GERI YUKLEME NOKTASI
# ============================================================

function New-SystemRestoreCheckpoint {
    Write-SectionHeader (T "SISTEM GERI YUKLEME NOKTASI OLUSTURMA")

    try {
        Enable-ComputerRestore -Drive "C:\" -ErrorAction SilentlyContinue
        Checkpoint-Computer -Description "WindowsSetup Script - $(Get-Date -Format 'dd.MM.yyyy HH:mm')" -RestorePointType "MODIFY_SETTINGS"
        Write-Log (T "Sistem geri yukleme noktasi olusturuldu.") "SUCCESS"
    }
    catch {
        Write-Log (T "Geri yukleme noktasi olusturulamadi: $_") "WARNING"
    }
}

function Restore-FromRestorePoint {
    Write-SectionHeader (T "GERI YUKLEME NOKTASINA DON")

    try {
        $RestorePoints = Get-ComputerRestorePoint -ErrorAction Stop
        if ($RestorePoints.Count -eq 0) {
            Write-Log (T "Hicbir geri yukleme noktasi bulunamadi.") "WARNING"
            return
        }

        Write-Host ""
        Write-Host (T "  Mevcut Geri Yukleme Noktalari:") -ForegroundColor White
        Write-Host ""

        for ($i = 0; $i -lt $RestorePoints.Count; $i++) {
            $Rp = $RestorePoints[$i]
            $DateStr = $Rp.CreationTime
            Write-Host (T "    [$($i+1)] #$($Rp.SequenceNumber) - $($Rp.Description) ($DateStr)") -ForegroundColor Cyan
        }

        Write-Host ""
        Write-Host (T "    [Q] Geri don") -ForegroundColor Yellow
        Write-Host ""
        $RpChoice = Read-Host (T "  Geri yuklenecek noktayi secin")

        if ($RpChoice -eq "Q" -or $RpChoice -eq "q") { return }

        $Idx = [int]$RpChoice - 1
        if ($Idx -ge 0 -and $Idx -lt $RestorePoints.Count) {
            $SelectedRp = $RestorePoints[$Idx]
            Write-Host ""
            Write-Host (T "  Secilen: #$($SelectedRp.SequenceNumber) - $($SelectedRp.Description)") -ForegroundColor White
            if (Confirm-Action (T "Bu geri yukleme noktasina donulsun mu? (Bilgisayar yeniden baslatilacak)")) {
                Write-Log (T "Geri yukleme noktasina donuluyor: #$($SelectedRp.SequenceNumber)") "WARNING"
                Restore-Computer -RestorePoint $SelectedRp.SequenceNumber -Confirm:$false
            }
            else {
                Write-Log (T "Geri yukleme iptal edildi.") "INFO"
            }
        }
        else {
            Write-Host (T "  Gecersiz secim!") -ForegroundColor Red
        }
    }
    catch {
        Write-Log (T "Geri yukleme noktalari alinamadi: $_") "ERROR"
    }
}

# ============================================================
# BOLUM 1: BLOATWARE KALDIRMA
# ============================================================

function Remove-Bloatware {
    Write-SectionHeader (T "BOLUM 1: BLOATWARE KALDIRMA")

    # Kategorilere ayrilmis uygulama listesi
    $Categories = @(
        @{
            Name = (T "Microsoft Gereksiz Uygulamalar")
            Apps = @(
                @{ Id = "Microsoft.549981C3F5F10";           Desc = (T "Cortana") }
                @{ Id = "Microsoft.BingNews";                Desc = (T "Bing Haberler") }
                @{ Id = "Microsoft.BingWeather";             Desc = (T "Bing Hava Durumu") }
                @{ Id = "Microsoft.BingFinance";             Desc = (T "Bing Finans") }
                @{ Id = "Microsoft.BingSports";              Desc = (T "Bing Spor") }
                @{ Id = "Microsoft.GetHelp";                 Desc = (T "Yardim Al") }
                @{ Id = "Microsoft.Getstarted";              Desc = (T "Ipuclari (Tips)") }
                @{ Id = "Microsoft.WindowsFeedbackHub";      Desc = (T "Geri Bildirim Hub'i") }
                @{ Id = "Microsoft.People";                  Desc = (T "Kisiler") }
                @{ Id = "Microsoft.WindowsMaps";             Desc = (T "Haritalar") }
                @{ Id = "Microsoft.PowerAutomateDesktop";    Desc = (T "Power Automate") }
            )
        }
        @{
            Name = (T "Medya & Eglence")
            Apps = @(
                @{ Id = "Microsoft.ZuneMusic";               Desc = (T "Groove Muzik") }
                @{ Id = "Microsoft.ZuneVideo";               Desc = (T "Filmler & TV") }
                @{ Id = "Microsoft.Microsoft3DViewer";        Desc = (T "3D Viewer") }
                @{ Id = "Microsoft.MicrosoftSolitaireCollection"; Desc = (T "Solitaire") }
                @{ Id = "Microsoft.MixedReality.Portal";     Desc = (T "Mixed Reality") }
                @{ Id = "Clipchamp.Clipchamp";               Desc = (T "Clipchamp") }
            )
        }
        @{
            Name = (T "Iletisim Uygulamalari")
            Apps = @(
                @{ Id = "Microsoft.SkypeApp";                Desc = (T "Skype") }
                @{ Id = "MicrosoftTeams";                    Desc = (T "Teams (Consumer)") }
                @{ Id = "Microsoft.YourPhone";               Desc = (T "Telefonunuz (Phone Link)") }
                @{ Id = "microsoft.windowscommunicationsapps"; Desc = (T "Mail & Takvim") }
                @{ Id = "Microsoft.OutlookForWindows";       Desc = (T "Outlook (Yeni)") }
            )
        }
        @{
            Name = (T "Uretkenlik")
            Apps = @(
                @{ Id = "Microsoft.Office.OneNote";          Desc = (T "OneNote (Store)") }
                @{ Id = "Microsoft.Todos";                   Desc = (T "Microsoft To Do") }
                @{ Id = "Microsoft.MicrosoftStickyNotes";    Desc = (T "Sticky Notes") }
                @{ Id = "Microsoft.WindowsAlarms";           Desc = (T "Alarlar & Saat") }
            )
        }
        @{
            Name = (T "Xbox & Oyun")
            Apps = @(
                @{ Id = "Microsoft.XboxApp";                 Desc = (T "Xbox Uygulamasi") }
                @{ Id = "Microsoft.XboxGameOverlay";         Desc = (T "Xbox Game Overlay") }
                @{ Id = "Microsoft.XboxGamingOverlay";       Desc = (T "Xbox Game Bar") }
                @{ Id = "Microsoft.XboxIdentityProvider";    Desc = (T "Xbox Identity") }
                @{ Id = "Microsoft.XboxSpeechToTextOverlay"; Desc = (T "Xbox Speech") }
                @{ Id = "Microsoft.Xbox.TCUI";               Desc = (T "Xbox TCUI") }
            )
        }
        @{
            Name = (T "3. Parti On Yuklu Uygulamalar")
            Apps = @(
                @{ Id = "SpotifyAB.SpotifyMusic";            Desc = (T "Spotify (on yuklu)") }
                @{ Id = "Disney.37853FC22B2CE";              Desc = (T "Disney+") }
                @{ Id = "BytedancePte.Ltd.TikTok";           Desc = (T "TikTok") }
                @{ Id = "5319275A.WhatsAppDesktop";          Desc = (T "WhatsApp (on yuklu)") }
                @{ Id = "Facebook.Facebook";                 Desc = (T "Facebook") }
                @{ Id = "Facebook.InstagramBeta";            Desc = (T "Instagram") }
                @{ Id = "AmazonVideo.PrimeVideo";            Desc = (T "Prime Video") }
                @{ Id = "king.com.CandyCrushSaga";           Desc = (T "Candy Crush Saga") }
                @{ Id = "king.com.CandyCrushSodaSaga";       Desc = (T "Candy Crush Soda") }
                @{ Id = "ROBLOX";                            Desc = (T "Roblox") }
                @{ Id = "A278AB0D.DragonManiaLegends";       Desc = (T "Dragon Mania") }
                @{ Id = "A278AB0D.MarchofEmpires";           Desc = (T "March of Empires") }
                @{ Id = "Fitbit.FitbitCoach";                Desc = (T "Fitbit") }
                @{ Id = "4DF9E0F8.Netflix";                  Desc = (T "Netflix") }
                @{ Id = "PandoraMediaInc.29680B314EFC2";     Desc = (T "Pandora") }
                @{ Id = "D5EA27B7.Duolingo";                 Desc = (T "Duolingo") }
                @{ Id = "LinkedIn.LinkedIn";                 Desc = (T "LinkedIn") }
            )
        }
    )

    $TotalRemoved = 0
    $TotalSkipped = 0

    for ($i = 0; $i -lt $Categories.Count; $i++) {
        $Cat = $Categories[$i]
        Write-Host ""
        Write-Host (T "  --- $($Cat.Name) ---") -ForegroundColor White
        Write-Host ""

        # Yuklu olanlari filtrele
        $InstalledApps = @()
        foreach ($App in $Cat.Apps) {
            $Package = Get-AppxPackage -Name $App.Id -AllUsers -ErrorAction SilentlyContinue
            if ($Package) {
                $InstalledApps += $App
            }
        }

        if ($InstalledApps.Count -eq 0) {
            Write-Log (T "Bu kategoride yuklu uygulama yok, atlaniyor.") "INFO"
            continue
        }

        # Yuklu uygulamalari listele
        for ($j = 0; $j -lt $InstalledApps.Count; $j++) {
            Write-Host (T "    [$($j+1)] $($InstalledApps[$j].Desc)") -ForegroundColor Cyan
        }

        Write-Host ""
        Write-Host (T "  [T] Tumunu kaldir") -ForegroundColor Green
        Write-Host (T "  [S] Sec (virgul ile, ornek: 1,3,5)") -ForegroundColor Yellow
        Write-Host (T "  [A] Atla (hicbirini kaldirma)") -ForegroundColor Red
        Write-Host ""
        $Choice = Read-Host (T "  Seciminiz")

        $AppsToRemove = @()

        if ($Choice -eq "T" -or $Choice -eq "t") {
            $AppsToRemove = $InstalledApps
        }
        elseif ($Choice -eq "S" -or $Choice -eq "s") {
            # Numara secimi iste
            $NumChoice = Read-Host (T "  Kaldirilacak numaralari girin (virgul ile, ornek: 1,3,5)")
            $Selections = $NumChoice -split "," | ForEach-Object { $_.Trim() }
            foreach ($Sel in $Selections) {
                $Idx = [int]$Sel - 1
                if ($Idx -ge 0 -and $Idx -lt $InstalledApps.Count) {
                    $AppsToRemove += $InstalledApps[$Idx]
                }
            }
        }
        elseif ($Choice -eq "A" -or $Choice -eq "a") {
            Write-Log (T "$($Cat.Name) kategorisi atlandi.") "INFO"
            $TotalSkipped += $InstalledApps.Count
            continue
        }
        else {
            Write-Log (T "Gecersiz secim, kategori atlandi.") "WARNING"
            $TotalSkipped += $InstalledApps.Count
            continue
        }

        # Secilen uygulamalari kaldir
        foreach ($App in $AppsToRemove) {
            try {
                Get-AppxPackage -Name $App.Id -AllUsers | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue
                Get-AppxProvisionedPackage -Online | Where-Object { $_.PackageName -like "*$($App.Id)*" } |
                    Remove-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue
                Write-Log (T "$($App.Desc) ($($App.Id)) kaldirildi.") "SUCCESS"
                $TotalRemoved++
            }
            catch {
                Write-Log (T "$($App.Desc) kaldirilamadi: $_") "ERROR"
            }
        }
    }

    Write-Host ""
    Write-Log (T "Bloatware temizligi tamamlandi: $TotalRemoved kaldirildi, $TotalSkipped atlandi.") "SUCCESS"
}



# ============================================================
# BOLUM 2: GIZLILIK AYARLARI
# ============================================================

function Set-PrivacySettings {
    Write-SectionHeader (T "BOLUM 2: GIZLILIK AYARLARI")

    $Items = @(
        @{ Num = 1;  Name = (T "Telemetri kapatma"); Action = {
            Set-RegistryValue -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection" -Name "AllowTelemetry" -Value 0
            Set-RegistryValue -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection" -Name "AllowTelemetry" -Value 0
            Set-RegistryValue -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection" -Name "MaxTelemetryAllowed" -Value 0
        }}
        @{ Num = 2;  Name = (T "Reklam kimligi devre disi birakma"); Action = {
            Set-RegistryValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\AdvertisingInfo" -Name "Enabled" -Value 0
            Set-RegistryValue -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\AdvertisingInfo" -Name "DisabledByGroupPolicy" -Value 1
        }}
        @{ Num = 3;  Name = (T "Aktivite gecmisi kapatma"); Action = {
            Set-RegistryValue -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System" -Name "EnableActivityFeed" -Value 0
            Set-RegistryValue -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System" -Name "PublishUserActivities" -Value 0
            Set-RegistryValue -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System" -Name "UploadUserActivities" -Value 0
        }}
        @{ Num = 4;  Name = (T "Konum izleme kapatma"); Action = {
            Set-RegistryValue -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\LocationAndSensors" -Name "DisableLocation" -Value 1
            Set-RegistryValue -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\LocationAndSensors" -Name "DisableWindowsLocationProvider" -Value 1
        }}
        @{ Num = 5;  Name = (T "Start menusu Bing arama kapatma"); Action = {
            Set-RegistryValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Search" -Name "BingSearchEnabled" -Value 0
            Set-RegistryValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Search" -Name "CortanaConsent" -Value 0
            Set-RegistryValue -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search" -Name "DisableWebSearch" -Value 1
        }}
        @{ Num = 6;  Name = (T "Tailored Experiences & Wi-Fi Sense kapatma"); Action = {
            Set-RegistryValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Privacy" -Name "TailoredExperiencesWithDiagnosticDataEnabled" -Value 0
            Set-RegistryValue -Path "HKLM:\SOFTWARE\Microsoft\WcmSvc\wifinetworkmanager\config" -Name "AutoConnectAllowedOEM" -Value 0
        }}
        @{ Num = 7;  Name = (T "Tani verileri minimuma cekme"); Action = {
            Set-RegistryValue -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection" -Name "LimitDiagnosticLogCollection" -Value 1
            Set-RegistryValue -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection" -Name "DisableDiagnosticDataViewer" -Value 1
        }}
        @{ Num = 8;  Name = (T "Clipboard gecmisi & bulut senkronizasyonu kapatma"); Action = {
            Set-RegistryValue -Path "HKCU:\SOFTWARE\Microsoft\Clipboard" -Name "EnableClipboardHistory" -Value 0
            Set-RegistryValue -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System" -Name "AllowClipboardHistory" -Value 0
            Set-RegistryValue -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System" -Name "AllowCrossDeviceClipboard" -Value 0
        }}
        @{ Num = 9;  Name = (T "El yazisi & yazma telemetrisi kapatma"); Action = {
            Set-RegistryValue -Path "HKLM:\SOFTWARE\Policies\Microsoft\InputPersonalization" -Name "RestrictImplicitInkCollection" -Value 1
            Set-RegistryValue -Path "HKLM:\SOFTWARE\Policies\Microsoft\InputPersonalization" -Name "RestrictImplicitTextCollection" -Value 1
            Set-RegistryValue -Path "HKCU:\SOFTWARE\Microsoft\InputPersonalization" -Name "RestrictImplicitInkCollection" -Value 1
            Set-RegistryValue -Path "HKCU:\SOFTWARE\Microsoft\InputPersonalization" -Name "RestrictImplicitTextCollection" -Value 1
            Set-RegistryValue -Path "HKCU:\SOFTWARE\Microsoft\InputPersonalization\TrainedDataStore" -Name "HarvestContacts" -Value 0
            Set-RegistryValue -Path "HKCU:\SOFTWARE\Microsoft\Personalization\Settings" -Name "AcceptedPrivacyPolicy" -Value 0
        }}
        @{ Num = 10; Name = (T "Online konusma tanima kapatma"); Action = {
            Set-RegistryValue -Path "HKCU:\SOFTWARE\Microsoft\Speech_OneCore\Settings\OnlineSpeechPrivacy" -Name "HasAccepted" -Value 0
            Set-RegistryValue -Path "HKLM:\SOFTWARE\Policies\Microsoft\InputPersonalization" -Name "AllowInputPersonalization" -Value 0
        }}
        @{ Num = 11; Name = (T "Kamera/mikrofon varsayilan erisimi kapatma"); Action = {
            Set-RegistryValue -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\webcam" -Name "Value" -Value "Deny" -Type "String"
            Set-RegistryValue -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\microphone" -Name "Value" -Value "Deny" -Type "String"
        }}
        @{ Num = 12; Name = (T "Telemetri Gorev Zamanlayicilarini (Task Scheduler) Temizleme"); Action = {
            $Tasks = @(
                "\Microsoft\Windows\Application Experience\Microsoft Compatibility Appraiser",
                "\Microsoft\Windows\Application Experience\ProgramDataUpdater",
                "\Microsoft\Windows\Application Experience\StartupAppTask",
                "\Microsoft\Windows\Customer Experience Improvement Program\Consolidator",
                "\Microsoft\Windows\Customer Experience Improvement Program\UsbCeip"
            )
            foreach ($Task in $Tasks) {
                Disable-ScheduledTask -TaskPath ($Task -replace '[^\\]+$', '') -TaskName ($Task -replace '^.*\\', '') -ErrorAction SilentlyContinue
            }
        }}
    )

    Write-Host ""
    foreach ($Item in $Items) {
        Write-Host (T "    [$($Item.Num)] $($Item.Name)") -ForegroundColor Cyan
    }
    Write-Host ""
    Write-Host (T "  [T] Tumunu uygula") -ForegroundColor Green
    Write-Host (T "  [S] Sec (virgul ile, ornek: 1,3,5)") -ForegroundColor Yellow
    Write-Host (T "  [A] Atla") -ForegroundColor Red
    Write-Host ""
    $Choice = Read-Host (T "  Seciminiz")

    $Selected = @()
    if ($Choice -eq "T" -or $Choice -eq "t") { $Selected = $Items }
    elseif ($Choice -eq "S" -or $Choice -eq "s") {
        $NumChoice = Read-Host (T "  Uygulanacak numaralari girin (ornek: 1,3,5)")
        $Nums = $NumChoice -split "," | ForEach-Object { $_.Trim() }
        $Selected = $Items | Where-Object { $Nums -contains [string]$_.Num }
    }
    elseif ($Choice -eq "A" -or $Choice -eq "a") { Write-Log (T "Gizlilik ayarlari atlandi.") "INFO"; return }
    else { Write-Log (T "Gecersiz secim, atlandi.") "WARNING"; return }

    foreach ($Item in $Selected) {
        Write-Log (T "$($Item.Name) uygulanıyor...") "INFO"
        & $Item.Action
    }

    Write-Host ""
    Write-Log (T "Gizlilik ayarlari tamamlandi.") "SUCCESS"
}

# ============================================================
# BOLUM 3: PERFORMANS OPTIMIZASYONU
# ============================================================

function Set-PerformanceOptimizations {
    Write-SectionHeader (T "BOLUM 3: PERFORMANS OPTIMIZASYONU")

    $Items = @(
        @{ Num = 1; Name = (T "Goruntusel efektleri performans moduna alma"); Action = {
            Set-RegistryValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" -Name "VisualFXSetting" -Value 2
            Set-RegistryValue -Path "HKCU:\Control Panel\Desktop" -Name "UserPreferencesMask" -Value ([byte[]](0x90,0x12,0x03,0x80,0x10,0x00,0x00,0x00)) -Type "Binary"
            Set-RegistryValue -Path "HKCU:\Control Panel\Desktop\WindowMetrics" -Name "MinAnimate" -Value "0" -Type "String"
            Set-RegistryValue -Path "HKCU:\Control Panel\Desktop" -Name "MenuShowDelay" -Value "0" -Type "String"
        }}
        @{ Num = 2; Name = (T "Guc plani High/Ultimate Performance yapma"); Action = {
            try {
                powercfg -duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61 2>$null
                $HighPerf = powercfg -list | Select-String "High performance|Yuksek performans" | ForEach-Object {
                    $_ -match '([a-fA-F0-9\-]{36})' | Out-Null; $Matches[1]
                }
                if ($HighPerf) { powercfg -setactive $HighPerf; Write-Log (T "High Performance ayarlandi.") "SUCCESS" }
                $Ultimate = powercfg -list | Select-String "Ultimate Performance" | ForEach-Object {
                    $_ -match '([a-fA-F0-9\-]{36})' | Out-Null; $Matches[1]
                }
                if ($Ultimate) { powercfg -setactive $Ultimate; Write-Log (T "Ultimate Performance ayarlandi.") "SUCCESS" }
            } catch { Write-Log (T "Guc plani ayarlanamadi: $_") "WARNING" }
        }}
        @{ Num = 3; Name = (T "Game Mode ve Game Bar kapatma"); Action = {
            Set-RegistryValue -Path "HKCU:\SOFTWARE\Microsoft\GameBar" -Name "AutoGameModeEnabled" -Value 0
            Set-RegistryValue -Path "HKCU:\SOFTWARE\Microsoft\GameBar" -Name "AllowAutoGameMode" -Value 0
            Set-RegistryValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\GameDVR" -Name "AppCaptureEnabled" -Value 0
            Set-RegistryValue -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\GameDVR" -Name "AllowGameDVR" -Value 0
            Set-RegistryValue -Path "HKCU:\System\GameConfigStore" -Name "GameDVR_Enabled" -Value 0
        }}
        @{ Num = 4; Name = (T "Arka plan uygulamalarini kapatma"); Action = {
            Set-RegistryValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" -Name "GlobalUserDisabled" -Value 1
            Set-RegistryValue -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" -Name "LetAppsRunInBackground" -Value 2
        }}
        @{ Num = 5; Name = (T "NTFS son erisim zaman damgasi kapatma"); Action = {
            try { fsutil behavior set DisableLastAccess 1 | Out-Null; Write-Log (T "NTFS LastAccess kapatildi.") "SUCCESS" }
            catch { Write-Log (T "NTFS LastAccess ayarlanamadi.") "WARNING" }
        }}
        @{ Num = 6; Name = (T "Gereksiz startup uygulamalarini kapatma"); Action = {
            $StartupApps = @("Microsoft.YourPhone", "Microsoft.Teams", "Spotify", "OneDrive")
            foreach ($App in $StartupApps) {
                $RegPath = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run"
                $Existing = Get-ItemProperty -Path $RegPath -Name "*$App*" -ErrorAction SilentlyContinue
                if ($Existing) {
                    Remove-ItemProperty -Path $RegPath -Name "*$App*" -ErrorAction SilentlyContinue
                    Write-Log (T "Startup'tan kaldirildi: $App") "SUCCESS"
                }
            }
        }}
        @{ Num = 7; Name = (T "Hizli Baslatma (Fast Startup) Kapatma"); Action = {
            Set-RegistryValue -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power" -Name "HiberbootEnabled" -Value 0
        }}
    )

    Write-Host ""
    foreach ($Item in $Items) { Write-Host (T "    [$($Item.Num)] $($Item.Name)") -ForegroundColor Cyan }
    Write-Host ""
    Write-Host (T "  [T] Tumunu uygula  [S] Sec (1,3,5)  [A] Atla") -ForegroundColor Yellow
    Write-Host ""
    $Choice = Read-Host (T "  Seciminiz")

    $Selected = @()
    if ($Choice -eq "T" -or $Choice -eq "t") { $Selected = $Items }
    elseif ($Choice -eq "S" -or $Choice -eq "s") {
        $NumChoice = Read-Host (T "  Numaralari girin (ornek: 1,3,5)")
        $Nums = $NumChoice -split "," | ForEach-Object { $_.Trim() }
        $Selected = $Items | Where-Object { $Nums -contains [string]$_.Num }
    }
    elseif ($Choice -eq "A" -or $Choice -eq "a") { Write-Log (T "Performans optimizasyonu atlandi.") "INFO"; return }
    else { Write-Log (T "Gecersiz secim, atlandi.") "WARNING"; return }

    foreach ($Item in $Selected) {
        Write-Log (T "$($Item.Name) uygulanıyor...") "INFO"
        & $Item.Action
    }

    Write-Host ""
    Write-Log (T "Performans optimizasyonu tamamlandi.") "SUCCESS"
}

# ============================================================
# BOLUM 4: WINDOWS AYARLARI & KISISELLESTIRME
# ============================================================

function Set-WindowsCustomization {
    Write-SectionHeader (T "BOLUM 4: WINDOWS AYARLARI & KISISELLESTIRME")

    $Items = @(
        @{ Num = 1; Name = (T "Dosya uzantilari gosterme"); Action = {
            Set-RegistryValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "HideFileExt" -Value 0
        }}
        @{ Num = 2; Name = (T "Gizli dosyalari gosterme"); Action = {
            Set-RegistryValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "Hidden" -Value 1
            Set-RegistryValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "ShowSuperHidden" -Value 1
        }}
        @{ Num = 3; Name = (T "Gorev cubugu duzenleme (Search ikon, Widgets/Chat/TaskView/Copilot kapat)"); Action = {
            Set-RegistryValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Search" -Name "SearchboxTaskbarMode" -Value 1
            Set-RegistryValue -Path "HKLM:\SOFTWARE\Policies\Microsoft\Dsh" -Name "AllowNewsAndInterests" -Value 0
            Set-RegistryValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "TaskbarDa" -Value 0
            Set-RegistryValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "TaskbarMn" -Value 0
            Set-RegistryValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "ShowTaskViewButton" -Value 0
            Set-RegistryValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "ShowCopilotButton" -Value 0
            Set-RegistryValue -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot" -Name "TurnOffWindowsCopilot" -Value 1
        }}
        @{ Num = 4; Name = (T "Windows 11 eski sag tik menusunu geri getirme"); Action = {
            Set-RegistryValue -Path "HKCU:\SOFTWARE\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32" -Name "(Default)" -Value "" -Type "String"
        }}
        @{ Num = 5; Name = (T "Karanlik mod aktif etme"); Action = {
            Set-RegistryValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Themes\Personalize" -Name "AppsUseLightTheme" -Value 0
            Set-RegistryValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Themes\Personalize" -Name "SystemUsesLightTheme" -Value 0
        }}
        @{ Num = 6; Name = (T "NumLock acik baslatma"); Action = {
            Set-RegistryValue -Path "Registry::HKEY_USERS\.DEFAULT\Control Panel\Keyboard" -Name "InitialKeyboardIndicators" -Value "2" -Type "String"
        }}
        @{ Num = 7; Name = (T "Start menusu onerileri kapatma"); Action = {
            Set-RegistryValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "Start_IrisRecommendations" -Value 0
            Set-RegistryValue -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Explorer" -Name "HideRecommendedSection" -Value 1
            Set-RegistryValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SubscribedContent-338388Enabled" -Value 0
        }}
        @{ Num = 8; Name = (T "Kilit ekrani reklamlari kapatma"); Action = {
            Set-RegistryValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "RotatingLockScreenOverlayEnabled" -Value 0
            Set-RegistryValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SubscribedContent-338387Enabled" -Value 0
            Set-RegistryValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SubscribedContent-338389Enabled" -Value 0
            Set-RegistryValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SubscribedContent-353698Enabled" -Value 0
        }}
        @{ Num = 9; Name = (T "Gereksiz bildirimler & otomatik uygulama yukleme kapatma"); Action = {
            Set-RegistryValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SubscribedContent-310093Enabled" -Value 0
            Set-RegistryValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SubscribedContent-338393Enabled" -Value 0
            Set-RegistryValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SoftLandingEnabled" -Value 0
            Set-RegistryValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\UserProfileEngagement" -Name "ScoobeSystemSettingEnabled" -Value 0
            Set-RegistryValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SilentInstalledAppsEnabled" -Value 0
            Set-RegistryValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "ContentDeliveryAllowed" -Value 0
            Set-RegistryValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "OemPreInstalledAppsEnabled" -Value 0
            Set-RegistryValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "PreInstalledAppsEnabled" -Value 0
            Set-RegistryValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "PreInstalledAppsEverEnabled" -Value 0
        }}
        @{ Num = 10; Name = (T "Windows 11 Gorev Cubugunu Sola Hizalama"); Action = {
            Set-RegistryValue -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "TaskbarAl" -Value 0
        }}
        @{ Num = 11; Name = (T "Microsoft Edge Arka Plan Calismasini Engelleme"); Action = {
            Set-RegistryValue -Path "HKLM:\SOFTWARE\Policies\Microsoft\MicrosoftEdge\Main" -Name "AllowPrelaunch" -Value 0
            Set-RegistryValue -Path "HKLM:\SOFTWARE\Policies\Microsoft\MicrosoftEdge\TabPreloader" -Name "AllowTabPreloading" -Value 0
        }}
    )

    Write-Host ""
    foreach ($Item in $Items) { Write-Host (T "    [$($Item.Num)] $($Item.Name)") -ForegroundColor Cyan }
    Write-Host ""
    Write-Host (T "  [T] Tumunu uygula  [S] Sec (1,3,5)  [A] Atla") -ForegroundColor Yellow
    Write-Host ""
    $Choice = Read-Host (T "  Seciminiz")

    $Selected = @()
    if ($Choice -eq "T" -or $Choice -eq "t") { $Selected = $Items }
    elseif ($Choice -eq "S" -or $Choice -eq "s") {
        $NumChoice = Read-Host (T "  Numaralari girin (ornek: 1,3,5)")
        $Nums = $NumChoice -split "," | ForEach-Object { $_.Trim() }
        $Selected = $Items | Where-Object { $Nums -contains [string]$_.Num }
    }
    elseif ($Choice -eq "A" -or $Choice -eq "a") { Write-Log (T "Windows ayarlari atlandi.") "INFO"; return }
    else { Write-Log (T "Gecersiz secim, atlandi.") "WARNING"; return }

    foreach ($Item in $Selected) {
        Write-Log (T "$($Item.Name) uygulanıyor...") "INFO"
        & $Item.Action
    }

    Write-Host ""
    Write-Log (T "Windows ayarlari ve kisisellestirme tamamlandi.") "SUCCESS"
}

# ============================================================
# BOLUM 5: SERVIS YONETIMI
# ============================================================

function Set-ServiceManagement {
    Write-SectionHeader (T "BOLUM 5: SERVIS YONETIMI")

    $Items = @(
        @{ Num = 1;  Name = (T "DiagTrack (Telemetri) devre disi birak"); Action = {
            Stop-Service -Name "DiagTrack" -Force -ErrorAction SilentlyContinue
            Set-Service -Name "DiagTrack" -StartupType Disabled -ErrorAction SilentlyContinue
            Write-Log (T "DiagTrack devre disi.") "SUCCESS"
        }}
        @{ Num = 2;  Name = (T "WAP Push Message Routing devre disi birak"); Action = {
            Stop-Service -Name "dmwappushservice" -Force -ErrorAction SilentlyContinue
            Set-Service -Name "dmwappushservice" -StartupType Disabled -ErrorAction SilentlyContinue
            Write-Log (T "WAP Push devre disi.") "SUCCESS"
        }}
        @{ Num = 3;  Name = (T "Faks Servisi devre disi birak"); Action = {
            Stop-Service -Name "Fax" -Force -ErrorAction SilentlyContinue
            Set-Service -Name "Fax" -StartupType Disabled -ErrorAction SilentlyContinue
            Write-Log (T "Fax devre disi.") "SUCCESS"
        }}
        @{ Num = 4;  Name = (T "Perakende Demo Servisi devre disi birak"); Action = {
            Stop-Service -Name "RetailDemo" -Force -ErrorAction SilentlyContinue
            Set-Service -Name "RetailDemo" -StartupType Disabled -ErrorAction SilentlyContinue
            Write-Log (T "RetailDemo devre disi.") "SUCCESS"
        }}
        @{ Num = 5;  Name = (T "Harita Indirme Yoneticisi devre disi birak"); Action = {
            Stop-Service -Name "MapsBroker" -Force -ErrorAction SilentlyContinue
            Set-Service -Name "MapsBroker" -StartupType Disabled -ErrorAction SilentlyContinue
            Write-Log (T "MapsBroker devre disi.") "SUCCESS"
        }}
        @{ Num = 6;  Name = (T "Konum Servisi devre disi birak"); Action = {
            Stop-Service -Name "lfsvc" -Force -ErrorAction SilentlyContinue
            Set-Service -Name "lfsvc" -StartupType Disabled -ErrorAction SilentlyContinue
            Write-Log (T "Konum Servisi devre disi.") "SUCCESS"
        }}
        @{ Num = 7;  Name = (T "Windows Insider Servisi devre disi birak"); Action = {
            Stop-Service -Name "wisvc" -Force -ErrorAction SilentlyContinue
            Set-Service -Name "wisvc" -StartupType Disabled -ErrorAction SilentlyContinue
            Write-Log (T "Windows Insider Servisi devre disi.") "SUCCESS"
        }}
        @{ Num = 8;  Name = (T "Windows Media Player Ag Servisi devre disi birak"); Action = {
            Stop-Service -Name "WMPNetworkSvc" -Force -ErrorAction SilentlyContinue
            Set-Service -Name "WMPNetworkSvc" -StartupType Disabled -ErrorAction SilentlyContinue
            Write-Log (T "WMPNetworkSvc devre disi.") "SUCCESS"
        }}
        @{ Num = 9;  Name = (T "Uzak Registry devre disi birak"); Action = {
            Stop-Service -Name "RemoteRegistry" -Force -ErrorAction SilentlyContinue
            Set-Service -Name "RemoteRegistry" -StartupType Disabled -ErrorAction SilentlyContinue
            Write-Log (T "RemoteRegistry devre disi.") "SUCCESS"
        }}
        @{ Num = 10; Name = (T "Distributed Link Tracking Client devre disi birak"); Action = {
            Stop-Service -Name "TrkWks" -Force -ErrorAction SilentlyContinue
            Set-Service -Name "TrkWks" -StartupType Disabled -ErrorAction SilentlyContinue
            Write-Log (T "TrkWks devre disi.") "SUCCESS"
        }}
        @{ Num = 11; Name = (T "SysMain (Superfetch) manuel yap"); Action = {
            Set-Service -Name "SysMain" -StartupType Manual -ErrorAction SilentlyContinue
            Write-Log (T "SysMain manuel yapildi.") "SUCCESS"
        }}
        @{ Num = 12; Name = (T "Windows Search Indexer manuel yap"); Action = {
            Set-Service -Name "WSearch" -StartupType Manual -ErrorAction SilentlyContinue
            Write-Log (T "WSearch manuel yapildi.") "SUCCESS"
        }}
    )

    Write-Host ""
    foreach ($Item in $Items) { Write-Host (T "    [$($Item.Num)] $($Item.Name)") -ForegroundColor Cyan }
    Write-Host ""
    Write-Host (T "  [T] Tumunu uygula  [S] Sec (1,3,5)  [A] Atla") -ForegroundColor Yellow
    Write-Host ""
    $Choice = Read-Host (T "  Seciminiz")

    $Selected = @()
    if ($Choice -eq "T" -or $Choice -eq "t") { $Selected = $Items }
    elseif ($Choice -eq "S" -or $Choice -eq "s") {
        $NumChoice = Read-Host (T "  Numaralari girin (ornek: 1,3,5)")
        $Nums = $NumChoice -split "," | ForEach-Object { $_.Trim() }
        $Selected = $Items | Where-Object { $Nums -contains [string]$_.Num }
    }
    elseif ($Choice -eq "A" -or $Choice -eq "a") { Write-Log (T "Servis yonetimi atlandi.") "INFO"; return }
    else { Write-Log (T "Gecersiz secim, atlandi.") "WARNING"; return }

    foreach ($Item in $Selected) {
        Write-Log (T "$($Item.Name) uygulanıyor...") "INFO"
        & $Item.Action
    }

    Write-Host ""
    Write-Log (T "Servis yonetimi tamamlandi.") "SUCCESS"
}

# ============================================================
# BOLUM 6: AG & DNS OPTIMIZASYONU
# ============================================================

function Set-NetworkOptimization {
    Write-SectionHeader (T "BOLUM 6: AG & DNS OPTIMIZASYONU")

    $Items = @(
        @{ Num = 1; Name = (T "DNS Degistirme (Cloudflare, Google, Quad9)"); Action = {
            Write-Host ""
            Write-Host (T "  DNS Saglayici Secin:") -ForegroundColor White
            Write-Host (T "  [1] Cloudflare (1.1.1.1)") -ForegroundColor Cyan
            Write-Host (T "  [2] Google (8.8.8.8)") -ForegroundColor Cyan
            Write-Host (T "  [3] Quad9 (9.9.9.9)") -ForegroundColor Cyan
            Write-Host (T "  [4] Degistirme") -ForegroundColor Yellow
            Write-Host ""
            $DnsChoice = Read-Host (T "  Seciminiz")

            $PrimaryDns = $null
            $SecondaryDns = $null

            switch ($DnsChoice) {
                "1" { $PrimaryDns = "1.1.1.1"; $SecondaryDns = "1.0.0.1"; break }
                "2" { $PrimaryDns = "8.8.8.8"; $SecondaryDns = "8.8.4.4"; break }
                "3" { $PrimaryDns = "9.9.9.9"; $SecondaryDns = "149.112.112.112"; break }
                "4" { Write-Log (T "DNS degistirilmedi.") "INFO"; break }
                default { Write-Log (T "Gecersiz secim, DNS degistirilmedi.") "WARNING"; break }
            }

            if ($PrimaryDns) {
                try {
                    $Adapters = Get-NetAdapter | Where-Object { $_.Status -eq "Up" }
                    foreach ($Adapter in $Adapters) {
                        Set-DnsClientServerAddress -InterfaceIndex $Adapter.ifIndex -ServerAddresses @($PrimaryDns, $SecondaryDns)
                        Write-Log (T "$($Adapter.Name) icin DNS ayarlandi: $PrimaryDns, $SecondaryDns") "SUCCESS"
                    }
                }
                catch { Write-Log (T "DNS ayarlanamadi: $_") "ERROR" }
            }
        }}
        @{ Num = 2; Name = (T "Nagle Algorithm devre disi birakma (oyun gecikmesini dusurur)"); Action = {
            $RegPath = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces"
            $Interfaces = Get-ChildItem $RegPath -ErrorAction SilentlyContinue
            foreach ($Interface in $Interfaces) {
                Set-RegistryValue -Path $Interface.PSPath -Name "TcpAckFrequency" -Value 1
                Set-RegistryValue -Path $Interface.PSPath -Name "TCPNoDelay" -Value 1
            }
            Write-Log (T "Nagle Algorithm devre disi birakildi.") "SUCCESS"
        }}
        @{ Num = 3; Name = (T "Network Throttling Index optimize etme"); Action = {
            Set-RegistryValue -Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" -Name "NetworkThrottlingIndex" -Value 0xFFFFFFFF
            Set-RegistryValue -Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" -Name "SystemResponsiveness" -Value 0
        }}
        @{ Num = 4; Name = (T "Otomatik proxy algilama kapatma"); Action = {
            Set-RegistryValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Internet Settings" -Name "AutoDetect" -Value 0
        }}
    )

    Write-Host ""
    foreach ($Item in $Items) { Write-Host (T "    [$($Item.Num)] $($Item.Name)") -ForegroundColor Cyan }
    Write-Host ""
    Write-Host (T "  [T] Tumunu uygula  [S] Sec (1,3)  [A] Atla") -ForegroundColor Yellow
    Write-Host ""
    $Choice = Read-Host (T "  Seciminiz")

    $Selected = @()
    if ($Choice -eq "T" -or $Choice -eq "t") { $Selected = $Items }
    elseif ($Choice -eq "S" -or $Choice -eq "s") {
        $NumChoice = Read-Host (T "  Numaralari girin (ornek: 1,3)")
        $Nums = $NumChoice -split "," | ForEach-Object { $_.Trim() }
        $Selected = $Items | Where-Object { $Nums -contains [string]$_.Num }
    }
    elseif ($Choice -eq "A" -or $Choice -eq "a") { Write-Log (T "Ag optimizasyonu atlandi.") "INFO"; return }
    else { Write-Log (T "Gecersiz secim, atlandi.") "WARNING"; return }

    foreach ($Item in $Selected) {
        Write-Log (T "$($Item.Name) uygulanıyor...") "INFO"
        & $Item.Action
    }

    Write-Host ""
    Write-Log (T "Ag ve DNS optimizasyonu tamamlandi.") "SUCCESS"
}

# ============================================================
# BOLUM 7: BAKIM & TEMIZLIK
# ============================================================

function Start-MaintenanceCleanup {
    Write-SectionHeader (T "BOLUM 7: BAKIM & TEMIZLIK")

    $Items = @(
        @{ Num = 1; Name = (T "Gecici dosyalari temizleme (Temp, Prefetch)"); Action = {
            $TempPaths = @("$env:TEMP", "C:\Windows\Temp", "C:\Windows\Prefetch", "$env:LOCALAPPDATA\Temp")
            $TotalCleaned = 0
            foreach ($Path in $TempPaths) {
                if (Test-Path $Path) {
                    $Files = Get-ChildItem -Path $Path -Recurse -Force -ErrorAction SilentlyContinue
                    $Count = ($Files | Measure-Object).Count
                    Remove-Item -Path "$Path\*" -Recurse -Force -ErrorAction SilentlyContinue
                    $TotalCleaned += $Count
                    Write-Log (T "$Path temizlendi ($Count oge).") "SUCCESS"
                }
            }
        }}
        @{ Num = 2; Name = (T "Windows Update onbellegini temizleme"); Action = {
            try {
                Stop-Service -Name wuauserv -Force -ErrorAction SilentlyContinue
                Remove-Item -Path "C:\Windows\SoftwareDistribution\Download\*" -Recurse -Force -ErrorAction SilentlyContinue
                Start-Service -Name wuauserv -ErrorAction SilentlyContinue
                Write-Log (T "Windows Update onbellegi temizlendi.") "SUCCESS"
            } catch { Write-Log (T "Windows Update onbellegi temizlenemedi: $_") "WARNING" }
        }}
        @{ Num = 3; Name = (T "Delivery Optimization dosyalarini temizleme"); Action = {
            try { Delete-DeliveryOptimizationCache -Force -ErrorAction SilentlyContinue; Write-Log (T "Delivery Optimization temizlendi.") "SUCCESS" }
            catch {
                Remove-Item -Path "C:\Windows\ServiceProfiles\NetworkService\AppData\Local\Microsoft\Windows\DeliveryOptimization\*" -Recurse -Force -ErrorAction SilentlyContinue
                Write-Log (T "Delivery Optimization temizlendi (alternatif yontem).") "SUCCESS"
            }
        }}
        @{ Num = 4; Name = (T "Thumbnail cache temizleme"); Action = {
            Remove-Item -Path "$env:LOCALAPPDATA\Microsoft\Windows\Explorer\thumbcache_*.db" -Force -ErrorAction SilentlyContinue
            Write-Log (T "Thumbnail cache temizlendi.") "SUCCESS"
        }}
        @{ Num = 5; Name = (T "Cop kutusunu bosaltma"); Action = {
            try { Clear-RecycleBin -Force -ErrorAction SilentlyContinue; Write-Log (T "Cop kutusu bosaltildi.") "SUCCESS" }
            catch { Write-Log (T "Cop kutusu bosaltilamadi veya zaten bos.") "INFO" }
        }}
        @{ Num = 6; Name = (T "OneDrive'i sistemden tamamen kaldirma"); Action = {
            Write-Log (T "OneDrive kaldiriliyor...") "INFO"
            try {
                Stop-Process -Name "OneDrive" -Force -ErrorAction SilentlyContinue
                Start-Sleep -Seconds 2

                $OneDrivePaths = @(
                    "$env:SystemRoot\System32\OneDriveSetup.exe",
                    "$env:SystemRoot\SysWOW64\OneDriveSetup.exe"
                )
                foreach ($P in $OneDrivePaths) {
                    if (Test-Path $P) { Start-Process $P -ArgumentList "/uninstall" -Wait -NoNewWindow }
                }

                $OneDriveFolders = @("$env:USERPROFILE\OneDrive", "$env:LOCALAPPDATA\Microsoft\OneDrive", "$env:PROGRAMDATA\Microsoft OneDrive", "C:\OneDriveTemp")
                foreach ($Folder in $OneDriveFolders) {
                    if (Test-Path $Folder) { Remove-Item -Path $Folder -Recurse -Force -ErrorAction SilentlyContinue }
                }

                Set-RegistryValue -Path "HKCR:\CLSID\{018D5C66-4533-4307-9B53-224DE2ED1FE6}" -Name "System.IsPinnedToNameSpaceTree" -Value 0
                Set-RegistryValue -Path "HKCR:\WOW6432Node\CLSID\{018D5C66-4533-4307-9B53-224DE2ED1FE6}" -Name "System.IsPinnedToNameSpaceTree" -Value 0
                Remove-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run" -Name "OneDrive" -ErrorAction SilentlyContinue

                Write-Log (T "OneDrive kaldirildi.") "SUCCESS"
            } catch { Write-Log (T "OneDrive kaldirma hatasi: $_") "ERROR" }
        }}
    )

    Write-Host ""
    foreach ($Item in $Items) { Write-Host (T "    [$($Item.Num)] $($Item.Name)") -ForegroundColor Cyan }
    Write-Host ""
    Write-Host (T "  [T] Tumunu uygula  [S] Sec (1,3,5)  [A] Atla") -ForegroundColor Yellow
    Write-Host ""
    $Choice = Read-Host (T "  Seciminiz")

    $Selected = @()
    if ($Choice -eq "T" -or $Choice -eq "t") { $Selected = $Items }
    elseif ($Choice -eq "S" -or $Choice -eq "s") {
        $NumChoice = Read-Host (T "  Numaralari girin (ornek: 1,3,5)")
        $Nums = $NumChoice -split "," | ForEach-Object { $_.Trim() }
        $Selected = $Items | Where-Object { $Nums -contains [string]$_.Num }
    }
    elseif ($Choice -eq "A" -or $Choice -eq "a") { Write-Log (T "Bakim ve temizlik atlandi.") "INFO"; return }
    else { Write-Log (T "Gecersiz secim, atlandi.") "WARNING"; return }

    foreach ($Item in $Selected) {
        Write-Log (T "$($Item.Name) uygulanıyor...") "INFO"
        & $Item.Action
    }

    Write-Host ""
    Write-Log (T "Bakim ve temizlik islemleri tamamlandi.") "SUCCESS"
}

# ============================================================
# BOLUM 8: UYGULAMA YUKLEME (WINGET)
# ============================================================

function Install-Applications {
    Write-SectionHeader (T "BOLUM 8: UYGULAMA YUKLEME (WINGET)")

    $WingetPath = Get-Command winget -ErrorAction SilentlyContinue
    if (-not $WingetPath) {
        Write-Log (T "winget bulunamadi! Microsoft Store'dan 'App Installer' yukleyin.") "ERROR"
        Write-Host ""
        Write-Host (T "  winget yuklemek icin:") -ForegroundColor Yellow
        Write-Host (T "  1. Microsoft Store'u acin") -ForegroundColor Yellow
        Write-Host (T "  2. 'App Installer' aratip yukleyin") -ForegroundColor Yellow
        Write-Host ""
        return
    }

    Write-Log (T "winget bulundu, uygulama yukleme baslatiliyor...") "INFO"

    # Kategori tanimlari
    $CatNames = @{
        "1" = (T "Tarayicilar")
        "2" = (T "Medya")
        "3" = (T "Arsiv & Dosya")
        "4" = (T "Gelistirici Araclari")
        "5" = (T "Iletisim")
        "6" = (T "Guvenlik")
        "7" = (T "Yardimci Araclar")
        "8" = (T "Runtime & Framework")
        "9" = (T "Oyun Platformlari")
    }

    $CatApps = @{
        "1" = @(
            @{ Key = "1"; Name = (T "Google Chrome");         Id = "Google.Chrome" }
            @{ Key = "2"; Name = (T "Mozilla Firefox");       Id = "Mozilla.Firefox" }
            @{ Key = "3"; Name = (T "Brave Browser");         Id = "Brave.Brave" }
            @{ Key = "4"; Name = (T "Opera GX");              Id = "Opera.OperaGX" }
        )
        "2" = @(
            @{ Key = "1"; Name = (T "VLC Media Player");      Id = "VideoLAN.VLC" }
            @{ Key = "2"; Name = (T "Spotify");               Id = "Spotify.Spotify" }
            @{ Key = "3"; Name = (T "foobar2000");            Id = "PeterPawlowski.foobar2000" }
        )
        "3" = @(
            @{ Key = "1"; Name = (T "7-Zip");                 Id = "7zip.7zip" }
            @{ Key = "2"; Name = (T "WinRAR");                Id = "RARLab.WinRAR" }
            @{ Key = "3"; Name = (T "Everything Search");     Id = "voidtools.Everything" }
        )
        "4" = @(
            @{ Key = "1"; Name = (T "Visual Studio Code");    Id = "Microsoft.VisualStudioCode" }
            @{ Key = "2"; Name = (T "Git");                   Id = "Git.Git" }
            @{ Key = "3"; Name = (T "Python 3");              Id = "Python.Python.3.12" }
            @{ Key = "4"; Name = (T "Node.js LTS");           Id = "OpenJS.NodeJS.LTS" }
            @{ Key = "5"; Name = (T "Windows Terminal");      Id = "Microsoft.WindowsTerminal" }
            @{ Key = "6"; Name = (T "Notepad++");             Id = "Notepad++.Notepad++" }
        )
        "5" = @(
            @{ Key = "1"; Name = (T "Discord");               Id = "Discord.Discord" }
            @{ Key = "2"; Name = (T "Telegram Desktop");      Id = "Telegram.TelegramDesktop" }
            @{ Key = "3"; Name = (T "Zoom");                  Id = "Zoom.Zoom" }
        )
        "6" = @(
            @{ Key = "1"; Name = (T "Malwarebytes");          Id = "Malwarebytes.Malwarebytes" }
            @{ Key = "2"; Name = (T "Bitwarden");             Id = "Bitwarden.Bitwarden" }
        )
        "7" = @(
            @{ Key = "1"; Name = (T "PowerToys");             Id = "Microsoft.PowerToys" }
            @{ Key = "2"; Name = (T "ShareX (Ekran Goruntusu)"); Id = "ShareX.ShareX" }
            @{ Key = "3"; Name = (T "qBittorrent");           Id = "qBittorrent.qBittorrent" }
            @{ Key = "4"; Name = (T "CPU-Z");                 Id = "CPUID.CPU-Z" }
            @{ Key = "5"; Name = (T "TreeSize Free");         Id = "JAMSoftware.TreeSize.Free" }
        )
        "8" = @(
            @{ Key = "1"; Name = (T ".NET Desktop Runtime 8"); Id = "Microsoft.DotNet.DesktopRuntime.8" }
            @{ Key = "2"; Name = (T "VC++ 2015-2022 Redist"); Id = "Microsoft.VCRedist.2015+.x64" }
            @{ Key = "3"; Name = (T "DirectX Runtime");       Id = "Microsoft.DirectX" }
        )
        "9" = @(
            @{ Key = "1"; Name = (T "Steam");                 Id = "Valve.Steam" }
            @{ Key = "2"; Name = (T "Epic Games Launcher");   Id = "EpicGames.EpicGamesLauncher" }
            @{ Key = "3"; Name = (T "EA App");                Id = "ElectronicArts.EADesktop" }
        )
    }

    while ($true) {
        Write-Host ""
        Write-Host "  +--------------------------------------+" -ForegroundColor DarkCyan
        Write-Host (T "  |      UYGULAMA YUKLEME MENUSU         |") -ForegroundColor DarkCyan
        Write-Host "  +--------------------------------------+" -ForegroundColor DarkCyan

        foreach ($Key in ($CatNames.Keys | Sort-Object)) {
            $CName = $CatNames[$Key]
            Write-Host (T "  |  [$Key] $CName") -ForegroundColor Cyan
        }

        Write-Host "  +--------------------------------------+" -ForegroundColor DarkCyan
        Write-Host (T "  |  [A] Tum Kategorileri Goster          |") -ForegroundColor Green
        Write-Host (T "  |  [Q] Cikis                            |") -ForegroundColor Yellow
        Write-Host "  +--------------------------------------+" -ForegroundColor DarkCyan
        Write-Host ""

        $CatChoice = Read-Host (T "  Kategori secin")

        if ($CatChoice -eq "Q" -or $CatChoice -eq "q") {
            break
        }

        if ($CatChoice -eq "A" -or $CatChoice -eq "a") {
            foreach ($Key in ($CatNames.Keys | Sort-Object)) {
                Write-Host ""
                Write-Host (T "  --- $($CatNames[$Key]) ---") -ForegroundColor White
                foreach ($App in $CatApps[$Key]) {
                    Write-Host (T "    [$($App.Key)] $($App.Name)") -ForegroundColor Cyan
                }
            }
            Write-Host ""
            continue
        }

        if ($CatNames.ContainsKey($CatChoice)) {
            $SelectedApps = $CatApps[$CatChoice]
            Write-Host ""
            Write-Host (T "  --- $($CatNames[$CatChoice]) ---") -ForegroundColor White
            Write-Host ""

            foreach ($App in $SelectedApps) {
                Write-Host (T "  [$($App.Key)] $($App.Name)") -ForegroundColor Cyan
            }
            Write-Host ""
            Write-Host (T "  [T] Tumunu Yukle") -ForegroundColor Green
            Write-Host (T "  [G] Geri") -ForegroundColor Yellow
            Write-Host ""

            $AppChoice = Read-Host (T "  Yuklenecek uygulamalari secin (virgul ile ayirin, ornek: 1,3)")

            if ($AppChoice -eq "G" -or $AppChoice -eq "g") { continue }

            $AppsToInstall = @()
            if ($AppChoice -eq "T" -or $AppChoice -eq "t") {
                $AppsToInstall = $SelectedApps
            }
            else {
                $Selections = $AppChoice -split "," | ForEach-Object { $_.Trim() }
                foreach ($Sel in $Selections) {
                    $Found = $SelectedApps | Where-Object { $_.Key -eq $Sel }
                    if ($Found) {
                        $AppsToInstall += $Found
                    }
                }
            }

            foreach ($App in $AppsToInstall) {
                Write-Log (T "$($App.Name) yukleniyor...") "INFO"
                try {
                    $Result = winget install --id $App.Id --accept-package-agreements --accept-source-agreements --silent 2>&1
                    if ($LASTEXITCODE -eq 0) {
                        Write-Log (T "$($App.Name) basariyla yuklendi.") "SUCCESS"
                    }
                    elseif ($Result -match "already installed") {
                        Write-Log (T "$($App.Name) zaten yuklu.") "INFO"
                    }
                    else {
                        Write-Log (T "$($App.Name) yuklenemedi. (Kod: $LASTEXITCODE)") "WARNING"
                    }
                }
                catch {
                    Write-Log (T "$($App.Name) yuklenirken hata: $_") "ERROR"
                }
            }
        }
        else {
            Write-Host (T "  Gecersiz secim!") -ForegroundColor Red
        }
    }

    Write-Host ""
    Write-Log (T "Uygulama yukleme tamamlandi.") "SUCCESS"
}

# ============================================================
# ANA MENU
# ============================================================

function Show-MainMenu {
    while ($true) {
        Write-Host ""
        Write-Banner

        Write-Host "  +----------------------------------------------+" -ForegroundColor DarkCyan
        Write-Host (T "  |              ANA MENU                        |") -ForegroundColor DarkCyan
        Write-Host "  +----------------------------------------------+" -ForegroundColor DarkCyan
        Write-Host (T "  |  [1] Bloatware Kaldirma                      |") -ForegroundColor Cyan
        Write-Host (T "  |  [2] Gizlilik Ayarlari                       |") -ForegroundColor Cyan
        Write-Host (T "  |  [3] Performans Optimizasyonu                |") -ForegroundColor Cyan
        Write-Host (T "  |  [4] Windows Ayarlari & Kisisellestirme      |") -ForegroundColor Cyan
        Write-Host (T "  |  [5] Servis Yonetimi                         |") -ForegroundColor Cyan
        Write-Host (T "  |  [6] Ag & DNS Optimizasyonu                  |") -ForegroundColor Cyan
        Write-Host (T "  |  [7] Bakim & Temizlik                        |") -ForegroundColor Cyan
        Write-Host (T "  |  [8] Uygulama Yukleme (winget)               |") -ForegroundColor Cyan
        Write-Host "  +----------------------------------------------+" -ForegroundColor DarkCyan
        Write-Host (T "  |  [A] TUMUNU CALISTIR (her biri onay sorar)   |") -ForegroundColor Green
        Write-Host (T "  |  [G] Geri Yukleme Noktasina Don               |") -ForegroundColor Magenta
        Write-Host (T "  |  [R] Bilgisayari Yeniden Baslat               |") -ForegroundColor Yellow
        Write-Host (T "  |  [Q] Cikis                                   |") -ForegroundColor Red
        Write-Host "  +----------------------------------------------+" -ForegroundColor DarkCyan
        Write-Host ""

        $Choice = Read-Host (T "  Seciminiz")
        $ChoiceUpper = $Choice.ToUpper()

        switch ($ChoiceUpper) {
            "1" { Remove-Bloatware; pause; break }
            "2" { Set-PrivacySettings; pause; break }
            "3" { Set-PerformanceOptimizations; pause; break }
            "4" { Set-WindowsCustomization; pause; break }
            "5" { Set-ServiceManagement; pause; break }
            "6" { Set-NetworkOptimization; pause; break }
            "7" { Start-MaintenanceCleanup; pause; break }
            "8" { Install-Applications; pause; break }
            "A" {
                Write-Host ""
                Write-Host (T "  Tum bolumler sirasiyla calistirilacak...") -ForegroundColor Green
                Write-Host (T "  (Her bolum baslangicinda onay sorulacak)") -ForegroundColor Yellow
                Write-Host ""
                New-SystemRestoreCheckpoint
                Remove-Bloatware
                Set-PrivacySettings
                Set-PerformanceOptimizations
                Set-WindowsCustomization
                Set-ServiceManagement
                Set-NetworkOptimization
                Start-MaintenanceCleanup
                Install-Applications
                Write-Host ""
                Write-Host $Separator -ForegroundColor Green
                Write-Host (T "  TUM ISLEMLER TAMAMLANDI!") -ForegroundColor Green
                Write-Host (T "  Log dosyasi: $LogFile") -ForegroundColor Cyan
                Write-Host $Separator -ForegroundColor Green
                Write-Host ""
                pause
                break
            }
            "G" {
                Restore-FromRestorePoint
                pause
                break
            }
            "R" {
                if (Confirm-Action (T "Bilgisayar yeniden baslatilsin mi?")) {
                    Write-Log (T "Bilgisayar yeniden baslatiliyor...") "WARNING"
                    Restart-Computer -Force
                }
                break
            }
            "Q" { Write-Host (T "  Gorusuruz!") -ForegroundColor Cyan; return }
            default { Write-Host (T "  Gecersiz secim!") -ForegroundColor Red; Start-Sleep -Seconds 1; break }
        }
    }
}

# ============================================================
# SCRIPT BASLANGIC NOKTASI
# ============================================================

Test-AdminPrivileges
Write-Log (T "WindowsSetup Script v$ScriptVersion baslatildi.") "INFO"
Write-Log (T "Isletim Sistemi: $(Get-CimInstance Win32_OperatingSystem | Select-Object -ExpandProperty Caption)") "INFO"
Write-Log (T "Kullanici: $env:USERNAME") "INFO"

Show-MainMenu

Write-Log (T "Script tamamlandi.") "INFO"
