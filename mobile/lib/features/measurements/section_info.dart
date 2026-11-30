/// Ölçüm detayındaki (i) butonlarının ebeveyn diliyle açıklamaları.
/// Kaynak: "Bu veriler doktora ne anlatır?" bölümü (OmniGait özet raporu).
abstract final class SectionInfo {
  static const foot =
      'Ayakkabının içindeki tabanlıkta 5 basınç sensörü var. Bunlar ayağın yere '
      'nasıl bastığını gösterir.\n\n'
      'Sağlıklı yürüyüşte her adım topukla başlar. Serebral palside çocuk sık sık '
      'parmak ucuna basabilir. Topuk basma oranının artması, parmak ucuna basmanın '
      'azaldığı anlamına gelir.\n\n'
      'Haritadaki renkler sadece basıncın yoğunluğunu gösterir, uyarı değildir.';

  static const knee =
      'Grafik, bir adım boyunca dizin kaç derece büküldüğünü gösterir. Gri alan '
      'sağlıklı çocukların aralığıdır.\n\n'
      'Çizginin grafiğin ilk yarısında (ayak yerdeyken) gri alanın üstünde kalması, '
      'dizin basarken bükük durduğunu gösterir. Buna çömelerek yürüme denir. İkinci '
      'yarıdaki (ayak havadayken) tepenin alçak olması ise dizin yeterince '
      'bükülmediğini, yani ayağın yere sürtebileceğini gösterir.\n\n'
      'Doktorunuz bu eğriyi tedavi kararlarında kullanır.';

  static const hip =
      'Kalçanın adım boyunca ne kadar büküldüğünü ve leğen kemiğinin öne ne kadar '
      'eğildiğini gösterir.\n\n'
      'Dizdeki ve ayaktaki sorunların bir kısmı kalçadan kaynaklanabilir. Doktorunuz '
      'bu bilgiyi diz ve ayak sonuçlarıyla birlikte değerlendirir.';

  static const symmetry =
      'İki bacak arasındaki farkı gösterir: adımın ne kadar sürdüğü, topuğun ne '
      'sıklıkla yere değdiği ve vücut yükünün iki ayağa nasıl dağıldığı.\n\n'
      'Farkların azalması, yürüyüşün daha dengeli hale geldiğini gösterir.';

  static const muscle =
      'Baldır kasının adım boyunca ne zaman çalıştığını gösterir. Yeşil alan, '
      'kasın sağlıklı yürüyüşte normalde çalıştığı bölümdür.\n\n'
      'Kasın bunun dışında, örneğin ayak havadayken ya da yere ilk değerken '
      'kasılması, kas sertliğiyle (spastisite) ilişkili olabilir ve parmak ucuna '
      'basmayı açıklayabilir.\n\n'
      'Bu ölçüm tek başına tanı koymaz. Doktorunuz muayene bulgularıyla birlikte '
      'değerlendirir.';

  static const walking =
      'Yürüme hızı, adım sayısı ve adım uzunluğu, çocuğun günlük hayatta ne kadar '
      'rahat hareket ettiğinin en önemli göstergeleri arasındadır.\n\n'
      'Hız ölçümü 10 metrelik düz yolda yapılır. Çocuk büyüdükçe adımı da uzar, '
      'doktorunuz bunu hesaba katar.';

  static const scissor =
      'Adım sırasında iki ayak bileğinin çok yaklaştığı ya da bacakların '
      'çaprazlandığı adımları sayar. Buna makas yürüyüşü denir.\n\n'
      'Sık olması takılma ve düşme riskini artırabilir. Doktorunuz bu bilgiyi kalça '
      'kaslarının değerlendirmesinde kullanır.';

  static const vitals =
      'Yürümenin çocuğunuzu ne kadar yorduğunu gösterir. Nabız yürüyüşten önce ve '
      'hemen sonra ölçülür.\n\n'
      '"Yorulma değeri", nabızdaki artışın yürüme hızına bölünmesiyle bulunur. '
      'Değer ne kadar düşükse yürüyüş o kadar az yorucudur. Tedaviyle düşmesi '
      'iyiye işarettir.\n\n'
      'Oksijen değerinin yürüyüşle düşmesi beklenen bir durum değildir. Düşerse '
      'uygulama sizi uyarır.';
}
