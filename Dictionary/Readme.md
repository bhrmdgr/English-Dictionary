# Dictionary App

Dictionary App, modern bir mimari olan VIPER yapısını temel alarak geliştirilmiş bir sözlük uygulamasıdır. Uygulama, kullanıcıların kelime araması yapmasına, detaylarını görüntülemesine ve kelime geçmişini yönetmesine olanak tanır. Projede **Unit Test** ve **UI Test** desteği bulunmaktadır, bu da hem iş mantığının hem de kullanıcı arayüzünün doğru çalıştığının güvence altına alınmasını sağlar.

---

## Genel Yapı

Uygulama, **Search**, **Detail** ve **LearnedList** ekranlarından oluşur. Her ekran kendi VIPER modülüne sahiptir.

---

## Özellikler

* Kelime arama ve detay görüntüleme
* Kelime tanımı, telaffuz, örnek cümle ve sesli okuma desteği
* Arama geçmişinin kaydedilmesi ve silinebilmesi
* Modern UIKit tabanlı arayüz
* Asenkron veri alma ve hata yönetimi

---

## Testler

## Unit Testler

### SearchPresenterTests

* `viewDidLoad` ile geçmiş aramaların View’da gösterilmesi
* Boş arama metni girildiğinde uyarı mesajının gösterilmesi
* Geçerli arama metni girildiğinde kelimenin kaydedilmesi ve Detail ekranına yönlendirme
* Geçmiş kelime seçildiğinde doğru Detail ekranına yönlendirme

### SearchInteractorTests

* Yeni arama kelimesinin geçmişe eklenmesi
* Tekrarlayan kelimelerin doğru işlenmesi (duplikasyon önlenmesi)
* Maksimum geçmiş kelime sayısına göre eski kelimelerin kaldırılması
* Boş kelime girişlerinin göz ardı edilmesi

### DetailPresenterTests

* `viewDidLoad` ile kelime detaylarının fetch edilmesi
* Başarılı fetch sonrası header ve anlam satırlarının View’da gösterilmesi
* "Öğrenildi" durumunun eklenip çıkarılması ve View’a yansıtılması
* Fetch veya işlem hatalarında uygun hata mesajlarının View’a iletilmesi

### LearnedListPresenterTests

* Ekran açıldığında öğrenilen kelimelerin yüklenmesi
* Yüklenen kelimelerin View’da listelenmesi
* Bir kelimenin seçilmesi durumunda doğru Detail ekranına yönlendirme
* Kelimenin silinmesi durumunda interactor aracılığıyla silme işleminin yapılması

### LearnedStoreTests

* Kelimenin eklenmesi ve varlığının doğrulanması
* Duplikat kelime eklenmemesi
* Kelimenin silinmesi ve silindiğinin doğrulanması
* Case-insensitive kelime kontrolü

### RecentsStoreTests

* Kelimenin eklenmesi ve geçmiş listesinde doğru şekilde yer alması
* Tekrarlayan kelimenin sona taşınması
* Maksimum kayıt sayısına göre eski kelimelerin silinmesi
* Tüm geçmişin temizlenmesi


### UI Testler

UI testleri, kullanıcı arayüzünün akışını otomatik olarak test eder. Gerçek kullanıcı etkileşimleri simüle edilerek arayüzdeki davranışlar doğrulanır.

Yapılan temel UI testleri:

* **test1_SearchWord_ShowsDetailPage:** Kullanıcı bir kelime aradığında detay sayfasının açılıp açılmadığını kontrol eder.
* **test2_SearchHistory_ShowsCorrectData:** Arama geçmişinin doğru şekilde görüntülendiğini test eder.
* **test3_DeleteHistoryItem_RemovesItem:** Geçmişten bir kelime silindiğinde listenin güncellenip güncellenmediğini doğrular.
* **test4_InvalidSearch_ShowsError:** Geçersiz veya boş arama durumunda hata mesajının gösterilmesini test eder.

---

## Kullanılan Teknolojiler

* **Swift** (UIKit tabanlı)
* **XCTest** (Unit & UI Test)
* **VIPER Architecture**
* **Mocking Frameworks** (Fake Service & Mock Interactor yapıları)

---

## Ekran Görüntüleri

<img src="https://github.com/user-attachments/assets/019d0357-af3f-47f1-9f4f-191ae1522476" alt="Simulator Screenshot 1" width="400"/>
<img src="https://github.com/user-attachments/assets/b4326978-6a20-4c0a-a047-c8a61107915a" alt="Simulator Screenshot 2" width="400"/>
<img src="https://github.com/user-attachments/assets/ac1144fe-d70d-4e80-84f9-3604328e558e" alt="Simulator Screenshot 3" width="400"/>
<img src="https://github.com/user-attachments/assets/870abf93-b09e-4a7c-ba5d-f647daf4b346" alt="Simulator Screenshot 4" width="400"/>


## Proje Hakkında

Dictionary App, kelime arama, kelime detaylarını görüntüleme ve öğrenilen kelimeleri takip etme özellikleri sunan bir iOS uygulamasıdır. VIPER mimarisi kullanılarak geliştirilmiştir ve kullanıcı deneyimini artırmak için geçmiş aramalar ve öğrenilen kelime listesi yönetimi gibi işlevler içerir.


