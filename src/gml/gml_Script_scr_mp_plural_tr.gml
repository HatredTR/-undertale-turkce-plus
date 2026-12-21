var _src = string(argument0);
if (_src == "" || _src == "%%%")
{
    return _src;
}
if (variable_global_exists("mp_no_plural") && global.mp_no_plural == 1)
{
    return _src;
}
var _is_coop = variable_global_exists("mp_state") && global.mp_state == 3 && variable_global_exists("mp_member_cnt") && global.mp_member_cnt >= 2;
var _hfr = scr_has_frisk_skin();
if (!_is_coop && _hfr != 0)
{
    return _src;
}
if ((string_pos("Frisk", _src) > 0 || string_pos("FRISK", _src) > 0 || string_pos("frisk", _src) > 0) && string_pos("Frisk ve diğerleri", _src) == 0 && string_pos("FRISK VE DİĞERLERİ", _src) == 0)
{
    if (_is_coop)
    {
        if (_hfr > 0)
        {
            _src = string_replace_all(_src, "Frisk'in", "Frisk ve diğerlerinin");
            _src = string_replace_all(_src, "Frisk'e", "Frisk ve diğerlerine");
            _src = string_replace_all(_src, "Frisk'i", "Frisk ve diğerlerini");
            _src = string_replace_all(_src, "Frisk'ten", "Frisk ve diğerlerinden");
            _src = string_replace_all(_src, "Frisk'te", "Frisk ve diğerlerinde");
            _src = string_replace_all(_src, "Frisk'le", "Frisk ve diğerleriyle");
            _src = string_replace_all(_src, "Frisk'im", "Frisk'im ve diğerleri");
            _src = string_replace_all(_src, "FRISK", "FRISK VE DİĞERLERİ");
            _src = string_replace_all(_src, "Frisk", "Frisk ve diğerleri");
            _src = string_replace_all(_src, "frisk", "Frisk ve diğerleri");
        }
        else
        {
            _src = string_replace_all(_src, "Frisk'in", "sizlerin");
            _src = string_replace_all(_src, "Frisk'e", "sizlere");
            _src = string_replace_all(_src, "Frisk'i", "sizleri");
            _src = string_replace_all(_src, "Frisk'ten", "sizlerden");
            _src = string_replace_all(_src, "Frisk'te", "sizlerde");
            _src = string_replace_all(_src, "Frisk'le", "sizlerle");
            _src = string_replace_all(_src, "Frisk'im", "sizler");
            _src = string_replace_all(_src, "FRISK", "SİZLER");
            _src = string_replace_all(_src, "Frisk", "sizler");
            _src = string_replace_all(_src, "frisk", "sizler");
        }
    }
    else if (_hfr == 0)
    {
        var _cnm = (variable_global_exists("charname") && global.charname != "" && string_lower(global.charname) != "frisk") ? global.charname : "dostum";
        _src = string_replace_all(_src, "Frisk'in", _cnm + "'in");
        _src = string_replace_all(_src, "Frisk'e", _cnm + "'e");
        _src = string_replace_all(_src, "Frisk'i", _cnm + "'i");
        _src = string_replace_all(_src, "Frisk'ten", _cnm + "'ten");
        _src = string_replace_all(_src, "Frisk'te", _cnm + "'te");
        _src = string_replace_all(_src, "Frisk'le", _cnm + "'le");
        _src = string_replace_all(_src, "FRISK", string_upper(_cnm));
        _src = string_replace_all(_src, "Frisk", _cnm);
    }
}
if (!_is_coop)
{
    return _src;
}
_src = string_replace_all(_src, "bir gence", "gençlere");
_src = string_replace_all(_src, "Bir gence", "Gençlere");
_src = string_replace_all(_src, "bir genç", "gençler");
_src = string_replace_all(_src, "Bir genç", "Gençler");
_src = string_replace_all(_src, "bir insanı", "insanları");
_src = string_replace_all(_src, "Bir insanı", "İnsanları");
_src = string_replace_all(_src, "bir insana", "insanlara");
_src = string_replace_all(_src, "Bir insana", "İnsanlara");
_src = string_replace_all(_src, "bir insanın", "insanların");
_src = string_replace_all(_src, "Bir insanın", "İnsanların");
_src = string_replace_all(_src, "bir insan olduğun", "insan olduğunuz");
_src = string_replace_all(_src, "bir insan", "insanlar");
_src = string_replace_all(_src, "Bir insan", "İnsanlar");
_src = string_replace_all(_src, "bir çocuğu", "çocukları");
_src = string_replace_all(_src, "Bir çocuğu", "Çocukları");
_src = string_replace_all(_src, "bir çocuğa", "çocuklara");
_src = string_replace_all(_src, "Bir çocuğa", "Çocuklara");
_src = string_replace_all(_src, "bir çocuk", "çocuklar");
_src = string_replace_all(_src, "Bir çocuk", "Çocuklar");
_src = string_replace_all(_src, "insan çocuğu", "insan çocukları");
_src = string_replace_all(_src, "insan çocuk", "insan çocuklar");
_src = string_replace_all(_src, "takip et", "takip edin");
_src = string_replace_all(_src, "Takip et", "Takip edin");
_src = string_replace_all(_src, "dikkat et", "dikkat edin");
_src = string_replace_all(_src, "Dikkat et", "Dikkat edin");
_src = string_replace_all(_src, "devam et", "devam edin");
_src = string_replace_all(_src, "Devam et", "Devam edin");
_src = string_replace_all(_src, "merak etme", "merak etmeyin");
_src = string_replace_all(_src, "Merak etme", "Merak etmeyin");
_src = string_replace_all(_src, "acele et", "acele edin");
_src = string_replace_all(_src, "Acele et", "Acele edin");
_src = string_replace_all(_src, "yardım et", "yardım edin");
_src = string_replace_all(_src, "Yardım et", "Yardım edin");
_src = string_replace_all(_src, "sakin ol", "sakin olun");
_src = string_replace_all(_src, "Sakin ol", "Sakin olun");
_src = string_replace_all(_src, "hazır ol", "hazır olun");
_src = string_replace_all(_src, "Hazır ol", "Hazır olun");
_src = string_replace_all(_src, "dikkatli ol", "dikkatli olun");
_src = string_replace_all(_src, "Dikkatli ol", "Dikkatli olun");
_src = string_replace_all(_src, "elimi sık", "elimi sıkın");
_src = string_replace_all(_src, "Elimi sık", "Elimi sıkın");
_src = string_replace_all(_src, "hoş geldin", "hoş geldiniz");
_src = string_replace_all(_src, "Hoş geldin", "Hoş geldiniz");
_src = string_replace_all(_src, "içinden geç", "içinden geçin");
_src = string_replace_all(_src, "şeyden geç", "şeyden geçin");
_src = string_replace_all(_src, "geri dön", "geri dönün");
_src = string_replace_all(_src, "Geri dön", "Geri dönün");
_src = string_replace_all(_src, "içeri gir", "içeri girin");
_src = string_replace_all(_src, "İçeri gir", "İçeri girin");
_src = string_replace_all(_src, "dışarı çık", "dışarı çıkın");
_src = string_replace_all(_src, "Dışarı çık", "Dışarı çıkın");
if (!variable_global_exists("mp_tr_pl_ver") || global.mp_tr_pl_ver != 4 || !variable_global_exists("mp_tr_pl_map") || !ds_exists(global.mp_tr_pl_map, ds_type_map))
{
    if (variable_global_exists("mp_tr_pl_map") && ds_exists(global.mp_tr_pl_map, ds_type_map))
    {
        ds_map_destroy(global.mp_tr_pl_map);
    }
    if (variable_global_exists("mp_tr_lo_map") && ds_exists(global.mp_tr_lo_map, ds_type_map))
    {
        ds_map_destroy(global.mp_tr_lo_map);
    }
    if (variable_global_exists("mp_tr_up_map") && ds_exists(global.mp_tr_up_map, ds_type_map))
    {
        ds_map_destroy(global.mp_tr_up_map);
    }
    var _lo = ds_map_create();
    var _up = ds_map_create();
    var _ups = "ABCDEFGHIJKLMNOPQRSTUVWXYZÇĞİÖŞÜÂÎÛ";
    var _los = "abcdefghıjklmnopqrstuvwxyzçğiöşüâîû";
    var _clen = string_length(_ups);
    for (var _ci = 1; _ci <= _clen; _ci += 1)
    {
        var _uc = string_char_at(_ups, _ci);
        var _lc = string_char_at(_los, _ci);
        ds_map_add(_lo, _uc, _lc);
        ds_map_add(_up, _lc, _uc);
    }
    global.mp_tr_lo_map = _lo;
    global.mp_tr_up_map = _up;
    var _m = ds_map_create();
    ds_map_add(_m, "sen", "siz");
    ds_map_add(_m, "seni", "sizi");
    ds_map_add(_m, "sana", "size");
    ds_map_add(_m, "senin", "sizin");
    ds_map_add(_m, "senden", "sizden");
    ds_map_add(_m, "sende", "sizde");
    ds_map_add(_m, "seninle", "sizinle");
    ds_map_add(_m, "senle", "sizinle");
    ds_map_add(_m, "sensiz", "sizsiz");
    ds_map_add(_m, "sensin", "sizsiniz");
    ds_map_add(_m, "seninki", "sizinki");
    ds_map_add(_m, "seninkini", "sizinkini");
    ds_map_add(_m, "seninkine", "sizinkine");
    ds_map_add(_m, "seninkinden", "sizinkinden");
    ds_map_add(_m, "sence", "sizce");
    ds_map_add(_m, "kendin", "kendiniz");
    ds_map_add(_m, "kendini", "kendinizi");
    ds_map_add(_m, "kendine", "kendinize");
    ds_map_add(_m, "kendinden", "kendinizden");
    ds_map_add(_m, "kendinde", "kendinizde");
    ds_map_add(_m, "kendinle", "kendinizle");
    ds_map_add(_m, "kendinin", "kendinizin");
    ds_map_add(_m, "evladım", "evlatlarım");
    ds_map_add(_m, "evladim", "evlatlarim");
    ds_map_add(_m, "evlat", "evlatlar");
    ds_map_add(_m, "küçüğüm", "küçüklerim");
    ds_map_add(_m, "çocuğum", "çocuklarım");
    ds_map_add(_m, "yavrum", "yavrularım");
    ds_map_add(_m, "ahbap", "ahbaplar");
    ds_map_add(_m, "evine", "evinize");
    ds_map_add(_m, "evinde", "evinizde");
    ds_map_add(_m, "evini", "evinizi");
    ds_map_add(_m, "evin", "eviniz");
    ds_map_add(_m, "odana", "odanıza");
    ds_map_add(_m, "odanda", "odanızda");
    ds_map_add(_m, "odanı", "odanızı");
    ds_map_add(_m, "yatağına", "yatağınıza");
    ds_map_add(_m, "yatağında", "yatağınızda");
    ds_map_add(_m, "yatağını", "yatağınızı");
    ds_map_add(_m, "arkanı", "arkanızı");
    ds_map_add(_m, "arkanda", "arkanızda");
    ds_map_add(_m, "arkandan", "arkanızdan");
    ds_map_add(_m, "önünde", "önünüzde");
    ds_map_add(_m, "önüne", "önünüze");
    ds_map_add(_m, "yanında", "yanınızda");
    ds_map_add(_m, "yanına", "yanınıza");
    ds_map_add(_m, "elini", "elinizi");
    ds_map_add(_m, "elin", "eliniz");
    ds_map_add(_m, "elinde", "elinizde");
    ds_map_add(_m, "gözlerini", "gözlerinizi");
    ds_map_add(_m, "gözlerin", "gözleriniz");
    ds_map_add(_m, "ruhun", "ruhunuz");
    ds_map_add(_m, "ruhunu", "ruhunuzu");
    ds_map_add(_m, "ruhunun", "ruhunuzun");
    ds_map_add(_m, "ruhuna", "ruhunuza");
    ds_map_add(_m, "canın", "canınız");
    ds_map_add(_m, "canını", "canınızı");
    ds_map_add(_m, "adın", "adınız");
    ds_map_add(_m, "adını", "adınızı");
    ds_map_add(_m, "kalbin", "kalbiniz");
    ds_map_add(_m, "kalbini", "kalbinizi");
    ds_map_add(_m, "yolun", "yolunuz");
    ds_map_add(_m, "yolunu", "yolunuzu");
    ds_map_add(_m, "yolunda", "yolunuzda");
    ds_map_add(_m, "sıran", "sıranız");
    ds_map_add(_m, "sıranı", "sıranızı");
    ds_map_add(_m, "kararın", "kararınız");
    ds_map_add(_m, "kararını", "kararınızı");
    ds_map_add(_m, "kaderin", "kaderiniz");
    ds_map_add(_m, "kaderini", "kaderinizi");
    ds_map_add(_m, "gücün", "gücünüz");
    ds_map_add(_m, "gücünü", "gücünüzü");
    ds_map_add(_m, "hayatın", "hayatınız");
    ds_map_add(_m, "hayatını", "hayatınızı");
    ds_map_add(_m, "hayatına", "hayatınıza");
    ds_map_add(_m, "zamanın", "zamanınız");
    ds_map_add(_m, "zamanını", "zamanınızı");
    ds_map_add(_m, "şansın", "şansınız");
    ds_map_add(_m, "kafan", "kafanız");
    ds_map_add(_m, "kafanı", "kafanızı");
    ds_map_add(_m, "mısın", "mısınız");
    ds_map_add(_m, "misin", "misiniz");
    ds_map_add(_m, "musun", "musunuz");
    ds_map_add(_m, "müsün", "müsünüz");
    ds_map_add(_m, "mıydın", "mıydınız");
    ds_map_add(_m, "miydin", "miydiniz");
    ds_map_add(_m, "muydun", "muydunuz");
    ds_map_add(_m, "müydün", "müydünüz");
    ds_map_add(_m, "değilsin", "değilsiniz");
    ds_map_add(_m, "değilsen", "değilseniz");
    ds_map_add(_m, "iyisin", "iyisiniz");
    ds_map_add(_m, "buradasın", "buradasınız");
    ds_map_add(_m, "oradasın", "oradasınız");
    ds_map_add(_m, "neredesin", "neredesiniz");
    ds_map_add(_m, "kimsin", "kimsiniz");
    ds_map_add(_m, "nesin", "nesiniz");
    ds_map_add(_m, "nasılsın", "nasılsınız");
    ds_map_add(_m, "haklısın", "haklısınız");
    ds_map_add(_m, "hazırsın", "hazırsınız");
    ds_map_add(_m, "güçlüsün", "güçlüsünüz");
    ds_map_add(_m, "cesursun", "cesursunuz");
    ds_map_add(_m, "yorgunsun", "yorgunsunuz");
    ds_map_add(_m, "üzgünsün", "üzgünsünüz");
    ds_map_add(_m, "mutlusun", "mutlusunuz");
    ds_map_add(_m, "harikasın", "harikasınız");
    ds_map_add(_m, "mükemmelsin", "mükemmelsiniz");
    ds_map_add(_m, "delisin", "delisiniz");
    ds_map_add(_m, "aptalsın", "aptalsınız");
    ds_map_add(_m, "salaksın", "salaksınız");
    ds_map_add(_m, "komiksin", "komiksiniz");
    ds_map_add(_m, "tuhafsın", "tuhafsınız");
    ds_map_add(_m, "farklısın", "farklısınız");
    ds_map_add(_m, "özelsin", "özelsiniz");
    ds_map_add(_m, "başarılıydın", "başarılıydınız");
    ds_map_add(_m, "buradaydın", "buradaydınız");
    ds_map_add(_m, "neredeydin", "neredeydiniz");
    ds_map_add(_m, "geldin", "geldiniz");
    ds_map_add(_m, "gittin", "gittiniz");
    ds_map_add(_m, "yaptın", "yaptınız");
    ds_map_add(_m, "ettin", "ettiniz");
    ds_map_add(_m, "dedin", "dediniz");
    ds_map_add(_m, "verdin", "verdiniz");
    ds_map_add(_m, "aldın", "aldınız");
    ds_map_add(_m, "gördün", "gördünüz");
    ds_map_add(_m, "buldun", "buldunuz");
    ds_map_add(_m, "bildin", "bildiniz");
    ds_map_add(_m, "duydun", "duydunuz");
    ds_map_add(_m, "kaldın", "kaldınız");
    ds_map_add(_m, "öldün", "öldünüz");
    ds_map_add(_m, "öldürdün", "öldürdünüz");
    ds_map_add(_m, "kurtardın", "kurtardınız");
    ds_map_add(_m, "kazandın", "kazandınız");
    ds_map_add(_m, "kaybettin", "kaybettiniz");
    ds_map_add(_m, "geçtin", "geçtiniz");
    ds_map_add(_m, "döndün", "döndünüz");
    ds_map_add(_m, "çıktın", "çıktınız");
    ds_map_add(_m, "girdin", "girdiniz");
    ds_map_add(_m, "tükettin", "tükettiniz");
    ds_map_add(_m, "söyledin", "söylediniz");
    ds_map_add(_m, "başardın", "başardınız");
    ds_map_add(_m, "unuttun", "unuttunuz");
    ds_map_add(_m, "denedin", "denediniz");
    ds_map_add(_m, "seçtin", "seçtiniz");
    ds_map_add(_m, "sordun", "sordunuz");
    ds_map_add(_m, "istedin", "istediniz");
    ds_map_add(_m, "attın", "attınız");
    ds_map_add(_m, "bıraktın", "bıraktınız");
    ds_map_add(_m, "baktın", "baktınız");
    ds_map_add(_m, "durdun", "durdunuz");
    ds_map_add(_m, "kaçtın", "kaçtınız");
    ds_map_add(_m, "endişelenme", "endişelenmeyin");
    ds_map_add(_m, "korkma", "korkmayın");
    ds_map_add(_m, "unutma", "unutmayın");
    ds_map_add(_m, "üzülme", "üzülmeyin");
    ds_map_add(_m, "bekle", "bekleyin");
    ds_map_add(_m, "dinle", "dinleyin");
    ds_map_add(_m, "dur", "durun");
    ds_map_add(_m, "gel", "gelin");
    ds_map_add(_m, "git", "gidin");
    ds_map_add(_m, "bak", "bakın");
    ds_map_add(_m, "kal", "kalın");
    ds_map_add(_m, "dön", "dönün");
    ds_map_add(_m, "saklan", "saklanın");
    ds_map_add(_m, "otur", "oturun");
    ds_map_add(_m, "uyan", "uyanın");
    ds_map_add(_m, "koş", "koşun");
    ds_map_add(_m, "yürü", "yürüyün");
    ds_map_add(_m, "kaybol", "kaybolun");
    ds_map_add(_m, "hadisene", "hadisenize");
    ds_map_add(_m, "baksana", "baksanıza");
    ds_map_add(_m, "istersen", "isterseniz");
    ds_map_add(_m, "yaparsan", "yaparsanız");
    ds_map_add(_m, "gidersen", "giderseniz");
    ds_map_add(_m, "gelirsen", "gelirseniz");
    ds_map_add(_m, "olursan", "olursanız");
    ds_map_add(_m, "verirsen", "verirseniz");
    ds_map_add(_m, "ölürsen", "ölürseniz");
    ds_map_add(_m, "kazanırsan", "kazanırsanız");
    ds_map_add(_m, "kaybedersen", "kaybederseniz");
    ds_map_add(_m, "kalırsan", "kalırsanız");
    ds_map_add(_m, "olduğun", "olduğunuz");
    ds_map_add(_m, "yaptığın", "yaptığınız");
    ds_map_add(_m, "geldiğin", "geldiğiniz");
    ds_map_add(_m, "gittiğin", "gittiğiniz");
    ds_map_add(_m, "istediğin", "istediğiniz");
    ds_map_add(_m, "istemediğin", "istemediğiniz");
    ds_map_add(_m, "bildiğin", "bildiğiniz");
    ds_map_add(_m, "gördüğün", "gördüğünüz");
    ds_map_add(_m, "söylediğin", "söylediğiniz");
    ds_map_add(_m, "verdiğin", "verdiğiniz");
    ds_map_add(_m, "aldığın", "aldığınız");
    ds_map_add(_m, "çıkacağını", "çıkacağınızı");
    ds_map_add(_m, "yapacağını", "yapacağınızı");
    ds_map_add(_m, "olacağını", "olacağınızı");
    ds_map_add(_m, "geleceğini", "geleceğinizi");
    ds_map_add(_m, "insan", "insanlar");
    ds_map_add(_m, "insanı", "insanları");
    ds_map_add(_m, "insana", "insanlara");
    ds_map_add(_m, "insanın", "insanların");
    ds_map_add(_m, "insandan", "insanlardan");
    ds_map_add(_m, "insanda", "insanlarda");
    ds_map_add(_m, "insanla", "insanlarla");
    ds_map_add(_m, "insansın", "insansınız");
    ds_map_add(_m, "genç", "gençler");
    ds_map_add(_m, "gence", "gençlere");
    ds_map_add(_m, "genci", "gençleri");
    ds_map_add(_m, "gencin", "gençlerin");
    ds_map_add(_m, "çocuk", "çocuklar");
    ds_map_add(_m, "çocuğu", "çocukları");
    ds_map_add(_m, "çocuğa", "çocuklara");
    ds_map_add(_m, "çocuğun", "çocukların");
    ds_map_add(_m, "çocuksun", "çocuksunuz");
    ds_map_add(_m, "dostum", "dostlarım");
    ds_map_add(_m, "arkadaşım", "arkadaşlarım");
    ds_map_add(_m, "tatlım", "tatlılarım");
    ds_map_add(_m, "canım", "canlarım");
    ds_map_add(_m, "balım", "ballarım");
    ds_map_add(_m, "ziyaretçi", "ziyaretçiler");
    ds_map_add(_m, "yolcu", "yolcular");
    ds_map_add(_m, "yabancı", "yabancılar");
    ds_map_add(_m, "kahraman", "kahramanlar");
    ds_map_add(_m, "yapma", "yapmayın");
    ds_map_add(_m, "etme", "etmeyin");
    ds_map_add(_m, "gitme", "gitmeyin");
    ds_map_add(_m, "gelme", "gelmeyin");
    ds_map_add(_m, "söyleme", "söylemeyin");
    ds_map_add(_m, "kaçma", "kaçmayın");
    ds_map_add(_m, "bırakma", "bırakmayın");
    ds_map_add(_m, "öldürme", "öldürmeyin");
    ds_map_add(_m, "bakma", "bakmayın");
    ds_map_add(_m, "dokunma", "dokunmayın");
    ds_map_add(_m, "konuşma", "konuşmayın");
    ds_map_add(_m, "ağlama", "ağlamayın");
    var _vb = "yendin yediniz|yedin yediniz|içtin içtiniz|tattın tattınız|bastın bastınız|ittin ittiniz|çektin çektiniz|açtın açtınız|koştun koştunuz|kaydın kaydınız|korudun korudunuz|koydun koydunuz|tuttun tuttunuz|vurdun vurdunuz|düştün düştünüz|çözdün çözdünüz|kırdın kırdınız|geldin geldiniz|gittin gittiniz|aldın aldınız|verdin verdiniz|buldun buldunuz|oldun oldunuz|kaldın kaldınız|yaptın yaptınız|ettin ettiniz|gördün gördünüz|bildin bildiniz|dedin dediniz|sevdin sevdiniz|istedin istediniz|geçtin geçtiniz|çıktın çıktınız|girdin girdiniz|döndün döndünüz|kaçtın kaçtınız|öldün öldünüz|seversin seversiniz|kazancın kazancınız";
    var _vbl = string_length(_vb);
    var _vp = 1;
    while (_vp <= _vbl)
    {
        var _ve = string_pos("|", string_copy(_vb, _vp, (_vbl - _vp) + 1));
        var _vi;
        if (_ve == 0)
        {
            _vi = string_copy(_vb, _vp, (_vbl - _vp) + 1);
            _vp = _vbl + 1;
        }
        else
        {
            _vi = string_copy(_vb, _vp, _ve - 1);
            _vp += _ve;
        }
        var _vs = string_pos(" ", _vi);
        if (_vs > 0)
        {
            var _vk = string_copy(_vi, 1, _vs - 1);
            if (!ds_map_exists(_m, _vk))
            {
                ds_map_add(_m, _vk, string_copy(_vi, _vs + 1, string_length(_vi) - _vs));
            }
        }
    }
    global.mp_tr_pl_map = _m;
    global.mp_tr_pl_ver = 4;
}
var _lmap = global.mp_tr_lo_map;
var _umap = global.mp_tr_up_map;
var _pmap = global.mp_tr_pl_map;
var _bs = "\";
var _len = string_length(_src);
var _out = "";
var _i = 1;
while (_i <= _len)
{
    var _ch = string_char_at(_src, _i);
    if (_ch == _bs)
    {
        var _nx = (_i < _len) ? string_char_at(_src, _i + 1) : "";
        var _sk = 2;
        if (_nx == "E" || _nx == "F" || _nx == "M" || _nx == "S" || _nx == "T" || _nx == "z" || _nx == "*" || _nx == ">")
        {
            _sk = 3;
        }
        if (((_i + _sk) - 1) > _len)
        {
            _sk = (_len - _i) + 1;
        }
        _out += string_copy(_src, _i, _sk);
        _i += _sk;
        continue;
    }
    if (_ch == "^")
    {
        var _sk2 = (_i < _len) ? 2 : 1;
        _out += string_copy(_src, _i, _sk2);
        _i += _sk2;
        continue;
    }
    if (ds_map_exists(_lmap, _ch) || ds_map_exists(_umap, _ch))
    {
        var _ws = _i;
        var _wl = "";
        var _first_up = ds_map_exists(_lmap, _ch);
        var _all_up = 1;
        while (_i <= _len)
        {
            var _wc = string_char_at(_src, _i);
            if (ds_map_exists(_lmap, _wc))
            {
                _wl += ds_map_find_value(_lmap, _wc);
                _i += 1;
            }
            else if (ds_map_exists(_umap, _wc))
            {
                _wl += _wc;
                _all_up = 0;
                _i += 1;
            }
            else
            {
                break;
            }
        }
        var _wlen = _i - _ws;
        var _orig = string_copy(_src, _ws, _wlen);
        var _rep = "";
        if (ds_map_exists(_pmap, _wl))
        {
            var _skip_insan = 0;
            if (_wl == "insan" && _i <= _len)
            {
                var _nx_pos = _i;
                while (_nx_pos <= _len && (string_char_at(_src, _nx_pos) == " " || string_char_at(_src, _nx_pos) == "&"))
                {
                    _nx_pos += 1;
                }
                if (_nx_pos <= _len)
                {
                    var _nx_s = string_lower(string_copy(_src, _nx_pos, min(6, (_len - _nx_pos) + 1)));
                    if (string_pos("ruh", _nx_s) == 1 || string_pos("çocu", _nx_s) == 1 || string_pos("cocu", _nx_s) == 1 || string_pos("ırk", _nx_s) == 1 || string_pos("tür", _nx_s) == 1 || string_pos("beden", _nx_s) == 1 || string_pos("vücu", _nx_s) == 1 || string_pos("kan", _nx_s) == 1 || string_pos("avla", _nx_s) == 1 || string_pos("yaka", _nx_s) == 1 || string_pos("gibi", _nx_s) == 1 || string_pos("şekl", _nx_s) == 1 || string_pos("sekl", _nx_s) == 1 || string_pos("olma", _nx_s) == 1 || string_pos("oldu", _nx_s) == 1 || string_pos("deği", _nx_s) == 1 || string_pos("degi", _nx_s) == 1 || string_pos("hak", _nx_s) == 1 || string_pos("yüz", _nx_s) == 1)
                    {
                        _skip_insan = 1;
                    }
                }
            }
            if (!_skip_insan)
            {
                _rep = ds_map_find_value(_pmap, _wl);
            }
        }
        else if (_wlen >= 7)
        {
            var _s5 = string_copy(_wl, _wlen - 4, 5);
            var _s6 = string_copy(_wl, _wlen - 5, 6);
            if (_s6 == "yorsun" || _s6 == "yordun" || _s6 == "muşsun" || _s5 == "ursun")
            {
                _rep = _wl + "uz";
            }
            else if (_s6 == "yorsan" || _s6 == "mışsın" || _s5 == "arsın" || _s5 == "ırsın" || _s6 == "mazsın")
            {
                _rep = _wl + "ız";
            }
            else if (_s6 == "mişsin" || _s5 == "ersin" || _s5 == "irsin" || _s6 == "mezsin")
            {
                _rep = _wl + "iz";
            }
            else if (_s6 == "müşsün" || _s5 == "ürsün")
            {
                _rep = _wl + "üz";
            }
            else if (_s5 == "dığın" || _s5 == "tığın")
            {
                _rep = _wl + "ız";
            }
            else if (_s5 == "diğin" || _s5 == "tiğin")
            {
                _rep = _wl + "iz";
            }
            else if (_s5 == "duğun" || _s5 == "tuğun")
            {
                _rep = _wl + "uz";
            }
            else if (_s5 == "düğün" || _s5 == "tüğün")
            {
                _rep = _wl + "üz";
            }
            else if (_s6 == "dığını" || _s6 == "tığını")
            {
                _rep = string_copy(_wl, 1, _wlen - 1) + "ızı";
            }
            else if (_s6 == "diğini" || _s6 == "tiğini")
            {
                _rep = string_copy(_wl, 1, _wlen - 1) + "izi";
            }
            else if (_s6 == "duğunu" || _s6 == "tuğunu")
            {
                _rep = string_copy(_wl, 1, _wlen - 1) + "uzu";
            }
            else if (_s6 == "düğünü" || _s6 == "tüğünü")
            {
                _rep = string_copy(_wl, 1, _wlen - 1) + "üzü";
            }
            else if (_s5 == "arsan" || _s5 == "ırsan" || _s6 == "mazsan")
            {
                _rep = _wl + "ız";
            }
            else if (_s5 == "ersen" || _s5 == "irsen" || _s6 == "mezsen")
            {
                _rep = _wl + "iz";
            }
            else if (_s5 == "ursan")
            {
                _rep = _wl + "uz";
            }
            else if (_s5 == "ürsen")
            {
                _rep = _wl + "üz";
            }
            else if (_wlen >= 8)
            {
                var _s7 = string_copy(_wl, _wlen - 6, 7);
                var _s3p = string_copy(_wl, _wlen - 2, 3);
                if (_s3p == "dın" || _s3p == "tın")
                {
                    _rep = _wl + "ız";
                }
                else if (_s3p == "din" || _s3p == "tin")
                {
                    _rep = _wl + "iz";
                }
                else if (_s3p == "dun" || _s3p == "tun")
                {
                    _rep = _wl + "uz";
                }
                else if (_s3p == "dün" || _s3p == "tün")
                {
                    _rep = _wl + "üz";
                }
                else if (_s7 == "acaksın" || _s7 == "malısın" || _s7 == "amazsın")
                {
                    _rep = _wl + "ız";
                }
                else if (_s7 == "eceksin" || _s7 == "melisin" || _s7 == "emezsin")
                {
                    _rep = _wl + "iz";
                }
                else if (_s6 == "acağın")
                {
                    _rep = _wl + "ız";
                }
                else if (_s6 == "eceğin")
                {
                    _rep = _wl + "iz";
                }
                else if (_s7 == "acağını")
                {
                    _rep = string_copy(_wl, 1, _wlen - 1) + "ızı";
                }
                else if (_s7 == "eceğini")
                {
                    _rep = string_copy(_wl, 1, _wlen - 1) + "izi";
                }
                else if (_s7 == "acağına")
                {
                    _rep = string_copy(_wl, 1, _wlen - 1) + "ıza";
                }
                else if (_s7 == "eceğine")
                {
                    _rep = string_copy(_wl, 1, _wlen - 1) + "ize";
                }
                else if (_wlen >= 10)
                {
                    var _s9 = string_copy(_wl, _wlen - 8, 9);
                    if (_s9 == "abilirsin" || _s9 == "ebilirsin")
                    {
                        _rep = _wl + "iz";
                    }
                }
            }
        }
        if (_rep == "")
        {
            _out += _orig;
        }
        else if (_all_up && _wlen >= 2)
        {
            var _ru = "";
            var _rlen = string_length(_rep);
            for (var _ri = 1; _ri <= _rlen; _ri += 1)
            {
                var _rc = string_char_at(_rep, _ri);
                _ru += (ds_map_exists(_umap, _rc) ? ds_map_find_value(_umap, _rc) : _rc);
            }
            _out += _ru;
        }
        else if (_first_up)
        {
            var _rc1 = string_char_at(_rep, 1);
            var _ru1 = ds_map_exists(_umap, _rc1) ? ds_map_find_value(_umap, _rc1) : _rc1;
            _out += (_ru1 + string_copy(_rep, 2, string_length(_rep) - 1));
        }
        else
        {
            _out += _rep;
        }
    }
    else
    {
        _out += _ch;
        _i += 1;
    }
}
return _out;
