<?php
/**
 * Los datos con los que HueTrivia arma sus preguntas (ver huetrivia.php).
 *
 * Acá no hay preguntas escritas: hay hechos. Para sumar variedad alcanza con
 * agregar una fila. Los textos van separados por `|`, siempre en este orden:
 */
const RH_TRIVIA_IDIOMAS = ['es', 'en', 'pt', 'fr', 'it', 'de', 'ru', 'ja', 'ko', 'zh'];

/**
 * Valores típicos de referencia de un adulto; se omite lo que varía demasiado.
 * clase: m mamífero, a ave, r reptil, n anfibio, p pez
 * dieta: h herbívoro, c carnívoro, o omnívoro
 * gest / incub en días, peso en kg, vel (máxima) en km/h, sue horas de sueño por
 * día, dien dientes, vida en años, pulso en reposo por minuto.
 */
const RH_TRIVIA_ANIMALES = [
    ['Perro|Dog|Cão|Chien|Cane|Hund|Собака|犬|개|狗', 'm', '', ['gest' => 63, 'sue' => 11, 'dien' => 42, 'vida' => 12, 'pulso' => 100]],
    ['Gato|Cat|Gato|Chat|Gatto|Katze|Кошка|猫|고양이|猫', 'm', 'c', ['gest' => 65, 'peso' => 4.5, 'vel' => 48, 'sue' => 13, 'dien' => 30, 'vida' => 15, 'pulso' => 180]],
    ['Conejo|Rabbit|Coelho|Lapin|Coniglio|Kaninchen|Кролик|ウサギ|토끼|兔子', 'm', 'h', ['gest' => 31, 'peso' => 2, 'sue' => 8, 'dien' => 28, 'vida' => 9, 'pulso' => 210]],
    ['Cobayo|Guinea pig|Porquinho-da-índia|Cochon d’Inde|Porcellino d’India|Meerschweinchen|Морская свинка|モルモット|기니피그|豚鼠', 'm', 'h', ['gest' => 65, 'peso' => 1, 'dien' => 20, 'vida' => 6, 'pulso' => 280]],
    ['Hámster dorado|Golden hamster|Hamster-dourado|Hamster doré|Criceto dorato|Goldhamster|Сирийский хомяк|ゴールデンハムスター|골든햄스터|金仓鼠', 'm', 'o', ['gest' => 16, 'peso' => 0.13, 'sue' => 14, 'dien' => 16, 'vida' => 2, 'pulso' => 400]],
    ['Rata|Rat|Rato-castanho|Rat|Ratto|Ratte|Крыса|ラット|쥐(래트)|大鼠', 'm', 'o', ['gest' => 22, 'peso' => 0.35, 'dien' => 16, 'vida' => 3, 'pulso' => 350]],
    ['Ratón|Mouse|Camundongo|Souris|Topo|Maus|Мышь|ハツカネズミ|생쥐|小鼠', 'm', 'o', ['gest' => 20, 'peso' => 0.02, 'vel' => 13, 'dien' => 16, 'vida' => 2, 'pulso' => 600]],
    ['Hurón|Ferret|Furão|Furet|Furetto|Frettchen|Хорёк|フェレット|페럿|雪貂', 'm', 'c', ['gest' => 42, 'peso' => 1.2, 'sue' => 14, 'dien' => 34, 'vida' => 8, 'pulso' => 220]],
    ['Chinchilla|Chinchilla|Chinchila|Chinchilla|Cincillà|Chinchilla|Шиншилла|チンチラ|친칠라|龙猫', 'm', 'h', ['gest' => 111, 'peso' => 0.5, 'dien' => 20, 'vida' => 13]],
    ['Caballo|Horse|Cavalo|Cheval|Cavallo|Pferd|Лошадь|馬|말|马', 'm', 'h', ['gest' => 340, 'peso' => 500, 'vel' => 70, 'sue' => 3, 'vida' => 27, 'pulso' => 36]],
    ['Vaca|Cow|Vaca|Vache|Mucca|Kuh|Корова|牛|소|奶牛', 'm', 'h', ['gest' => 283, 'peso' => 650, 'sue' => 4, 'dien' => 32, 'vida' => 20, 'pulso' => 65]],
    ['Oveja|Sheep|Ovelha|Mouton|Pecora|Schaf|Овца|羊|양|绵羊', 'm', 'h', ['gest' => 147, 'peso' => 80, 'sue' => 4, 'dien' => 32, 'vida' => 11, 'pulso' => 80]],
    ['Cabra|Goat|Cabra|Chèvre|Capra|Ziege|Коза|ヤギ|염소|山羊', 'm', 'h', ['gest' => 150, 'peso' => 60, 'sue' => 5, 'dien' => 32, 'vida' => 16, 'pulso' => 80]],
    ['Cerdo|Pig|Porco|Cochon|Maiale|Schwein|Свинья|豚|돼지|猪', 'm', 'o', ['gest' => 114, 'peso' => 200, 'vel' => 17, 'sue' => 8, 'dien' => 44, 'vida' => 17, 'pulso' => 75]],
    ['Burro|Donkey|Burro|Âne|Asino|Esel|Осёл|ロバ|당나귀|驴', 'm', 'h', ['gest' => 365, 'peso' => 200, 'sue' => 3, 'vida' => 30]],
    ['Dromedario|Dromedary|Dromedário|Dromadaire|Dromedario|Dromedar|Дромадер|ヒトコブラクダ|단봉낙타|单峰骆驼', 'm', 'h', ['gest' => 390, 'peso' => 500, 'vel' => 65, 'dien' => 34, 'vida' => 40]],
    ['Jirafa|Giraffe|Girafa|Girafe|Giraffa|Giraffe|Жираф|キリン|기린|长颈鹿', 'm', 'h', ['gest' => 450, 'peso' => 1100, 'vel' => 55, 'dien' => 32, 'vida' => 25]],
    ['Elefante africano|African elephant|Elefante-africano|Éléphant d’Afrique|Elefante africano|Afrikanischer Elefant|Африканский слон|アフリカゾウ|아프리카코끼리|非洲象', 'm', 'h', ['gest' => 640, 'peso' => 5500, 'vel' => 25, 'sue' => 3, 'vida' => 65, 'pulso' => 28]],
    ['León|Lion|Leão|Lion|Leone|Löwe|Лев|ライオン|사자|狮子', 'm', 'c', ['gest' => 108, 'peso' => 190, 'vel' => 75, 'dien' => 30, 'vida' => 14]],
    ['Tigre|Tiger|Tigre|Tigre|Tigre|Tiger|Тигр|トラ|호랑이|老虎', 'm', 'c', ['gest' => 105, 'peso' => 200, 'dien' => 30, 'vida' => 15]],
    ['Guepardo|Cheetah|Guepardo|Guépard|Ghepardo|Gepard|Гепард|チーター|치타|猎豹', 'm', 'c', ['gest' => 93, 'peso' => 50, 'vel' => 105, 'dien' => 30, 'vida' => 11]],
    ['Koala|Koala|Coala|Koala|Koala|Koala|Коала|コアラ|코알라|考拉', 'm', 'h', ['gest' => 35, 'peso' => 10, 'sue' => 20, 'dien' => 30, 'vida' => 14]],
    ['Canguro rojo|Red kangaroo|Canguru-vermelho|Kangourou roux|Canguro rosso|Rotes Riesenkänguru|Рыжий кенгуру|アカカンガルー|붉은캥거루|红袋鼠', 'm', 'h', ['gest' => 33, 'peso' => 70, 'vel' => 60, 'vida' => 18]],
    ['Oso pardo|Brown bear|Urso-pardo|Ours brun|Orso bruno|Braunbär|Бурый медведь|ヒグマ|불곰|棕熊', 'm', 'o', ['peso' => 300, 'vel' => 50, 'dien' => 42, 'vida' => 25]],
    ['Mapache|Raccoon|Guaxinim|Raton laveur|Procione|Waschbär|Енот|アライグマ|라쿤|浣熊', 'm', 'o', ['gest' => 63, 'peso' => 8, 'dien' => 40]],
    ['Delfín|Dolphin|Golfinho|Dauphin|Delfino|Delfin|Дельфин|イルカ|돌고래|海豚', 'm', 'c', ['gest' => 365, 'vida' => 45]],
    ['Murciélago|Bat|Morcego|Chauve-souris|Pipistrello|Fledermaus|Летучая мышь|コウモリ|박쥐|蝙蝠', 'm', '', []],
    ['Ballena azul|Blue whale|Baleia-azul|Baleine bleue|Balenottera azzurra|Blauwal|Синий кит|シロナガスクジラ|대왕고래|蓝鲸', 'm', 'c', ['vida' => 85]],
    ['Ornitorrinco|Platypus|Ornitorrinco|Ornithorynque|Ornitorinco|Schnabeltier|Утконос|カモノハシ|오리너구리|鸭嘴兽', 'm', 'c', []],
    ['Foca|Seal|Foca|Phoque|Foca|Robbe|Тюлень|アザラシ|물범|海豹', 'm', 'c', []],
    ['Gallina|Hen|Galinha|Poule|Gallina|Huhn|Курица|ニワトリ|닭|母鸡', 'a', 'o', ['incub' => 21, 'vel' => 14, 'vida' => 8]],
    ['Pato|Duck|Pato|Canard|Anatra|Ente|Утка|アヒル|오리|鸭子', 'a', 'o', ['incub' => 28]],
    ['Ganso|Goose|Ganso|Oie|Oca|Gans|Гусь|ガチョウ|거위|鹅', 'a', 'h', ['incub' => 30, 'vida' => 20]],
    ['Pavo|Turkey|Peru|Dinde|Tacchino|Truthahn|Индейка|七面鳥|칠면조|火鸡', 'a', 'o', ['incub' => 28]],
    ['Codorniz|Quail|Codorna|Caille|Quaglia|Wachtel|Перепел|ウズラ|메추라기|鹌鹑', 'a', 'o', ['incub' => 17, 'vida' => 3]],
    ['Canario|Canary|Canário|Canari|Canarino|Kanarienvogel|Канарейка|カナリア|카나리아|金丝雀', 'a', '', ['incub' => 14, 'vida' => 10]],
    ['Periquito australiano|Budgerigar|Periquito-australiano|Perruche ondulée|Parrocchetto ondulato|Wellensittich|Волнистый попугай|セキセイインコ|사랑앵무|虎皮鹦鹉', 'a', '', ['incub' => 18, 'vida' => 8]],
    ['Guacamayo|Macaw|Arara|Ara|Ara|Ara|Ара|コンゴウインコ|마코앵무|金刚鹦鹉', 'a', '', ['incub' => 26, 'vida' => 50]],
    ['Avestruz|Ostrich|Avestruz|Autruche|Struzzo|Strauß|Страус|ダチョウ|타조|鸵鸟', 'a', 'o', ['incub' => 42, 'peso' => 120, 'vel' => 70, 'vida' => 40]],
    ['Pingüino emperador|Emperor penguin|Pinguim-imperador|Manchot empereur|Pinguino imperatore|Kaiserpinguin|Императорский пингвин|コウテイペンギン|황제펭귄|帝企鹅', 'a', 'c', ['incub' => 65, 'peso' => 30, 'vida' => 20]],
    ['Iguana verde|Green iguana|Iguana-verde|Iguane vert|Iguana verde|Grüner Leguan|Зелёная игуана|グリーンイグアナ|초록이구아나|绿鬣蜥', 'r', 'h', []],
    ['Tortuga gigante de Galápagos|Galápagos tortoise|Tartaruga-das-galápagos|Tortue géante des Galápagos|Tartaruga delle Galápagos|Galápagos-Riesenschildkröte|Галапагосская черепаха|ガラパゴスゾウガメ|갈라파고스땅거북|加拉帕戈斯象龟', 'r', 'h', ['vida' => 120]],
    ['Camaleón|Chameleon|Camaleão|Caméléon|Camaleonte|Chamäleon|Хамелеон|カメレオン|카멜레온|变色龙', 'r', '', []],
    ['Cocodrilo|Crocodile|Crocodilo|Crocodile|Coccodrillo|Krokodil|Крокодил|ワニ|악어|鳄鱼', 'r', 'c', []],
    ['Pitón|Python|Píton|Python|Pitone|Python|Питон|ニシキヘビ|비단뱀|蟒蛇', 'r', 'c', []],
    ['Gecko|Gecko|Lagartixa|Gecko|Geco|Gecko|Геккон|ヤモリ|도마뱀붙이|壁虎', 'r', '', []],
    ['Rana|Frog|Rã|Grenouille|Rana|Frosch|Лягушка|カエル|개구리|青蛙', 'n', 'c', []],
    ['Sapo|Toad|Sapo|Crapaud|Rospo|Kröte|Жаба|ヒキガエル|두꺼비|蟾蜍', 'n', 'c', []],
    ['Salamandra|Salamander|Salamandra|Salamandre|Salamandra|Salamander|Саламандра|サンショウウオ|도롱뇽|蝾螈', 'n', 'c', []],
    ['Ajolote|Axolotl|Axolote|Axolotl|Axolotl|Axolotl|Аксолотль|ウーパールーパー|아홀로틀|美西钝口螈', 'n', 'c', []],
    ['Caballito de mar|Seahorse|Cavalo-marinho|Hippocampe|Cavalluccio marino|Seepferdchen|Морской конёк|タツノオトシゴ|해마|海马', 'p', '', []],
    ['Anguila|Eel|Enguia|Anguille|Anguilla|Aal|Угорь|ウナギ|뱀장어|鳗鱼', 'p', 'c', []],
    ['Tiburón|Shark|Tubarão|Requin|Squalo|Hai|Акула|サメ|상어|鲨鱼', 'p', 'c', []],
    ['Raya|Stingray|Arraia|Raie|Razza|Rochen|Скат|エイ|가오리|鳐鱼', 'p', 'c', []],
];

const RH_TRIVIA_CLASES = [
    'm' => 'mamífero|mammal|mamífero|mammifère|mammifero|Säugetier|млекопитающее|哺乳類|포유류|哺乳动物',
    'a' => 'ave|bird|ave|oiseau|uccello|Vogel|птица|鳥類|조류|鸟类',
    'r' => 'reptil|reptile|réptil|reptile|rettile|Reptil|рептилия|爬虫類|파충류|爬行动物',
    'n' => 'anfibio|amphibian|anfíbio|amphibien|anfibio|Amphibie|амфибия|両生類|양서류|两栖动物',
    'p' => 'pez|fish|peixe|poisson|pesce|Fisch|рыба|魚類|어류|鱼类',
];

const RH_TRIVIA_DIETAS = [
    'h' => 'herbívoro|herbivore|herbívoro|herbivore|erbivoro|Pflanzenfresser|травоядное|草食動物|초식동물|草食动物',
    'c' => 'carnívoro|carnivore|carnívoro|carnivore|carnivoro|Fleischfresser|плотоядное|肉食動物|육식동물|肉食动物',
    'o' => 'omnívoro|omnivore|onívoro|omnivore|onnivoro|Allesfresser|всеядное|雑食動物|잡식동물|杂食动物',
];

/** [nombre de la medida, unidad, cuánto tienen que diferir dos valores para compararlos] */
const RH_TRIVIA_MEDIDAS = [
    'gest' => ['Duración de la gestación|Length of pregnancy|Duração da gestação|Durée de la gestation|Durata della gestazione|Tragzeit|Срок беременности|妊娠期間|임신 기간|怀孕期', 'días|days|dias|jours|giorni|Tage|дн.|日|일|天', 1.25],
    'incub' => ['Incubación de los huevos|Egg incubation time|Incubação dos ovos|Incubation des œufs|Incubazione delle uova|Brutdauer der Eier|Срок насиживания яиц|卵がかえるまでの日数|알을 품는 기간|孵蛋时间', 'días|days|dias|jours|giorni|Tage|дн.|日|일|天', 1.2],
    'peso' => ['Peso adulto|Adult weight|Peso adulto|Poids adulte|Peso da adulto|Gewicht ausgewachsen|Вес взрослой особи|成体の体重|다 자란 몸무게|成年体重', 'kg|kg|kg|kg|kg|kg|кг|kg|kg|千克', 1.8],
    'vel' => ['Velocidad máxima|Top speed|Velocidade máxima|Vitesse maximale|Velocità massima|Höchstgeschwindigkeit|Максимальная скорость|最高速度|최고 속도|最高速度', 'km/h|km/h|km/h|km/h|km/h|km/h|км/ч|km/h|km/h|公里/时', 1.3],
    'sue' => ['Horas de sueño por día|Hours of sleep per day|Horas de sono por dia|Heures de sommeil par jour|Ore di sonno al giorno|Schlaf pro Tag|Сон в сутки|1日の睡眠時間|하루 수면 시간|每天睡眠时间', 'h|h|h|h|h|Std.|ч|時間|시간|小时', 1.4],
    'dien' => ['Dientes de un adulto|Adult teeth|Dentes de um adulto|Dents à l’âge adulte|Denti da adulto|Zähne ausgewachsen|Число зубов у взрослого|成体の歯の数|다 자란 개체의 이빨 수|成年牙齿数量', '|||||||本|개|颗', 1.12],
    'vida' => ['Esperanza de vida|Life expectancy|Expectativa de vida|Espérance de vie|Aspettativa di vita|Lebenserwartung|Продолжительность жизни|寿命|평균 수명|平均寿命', 'años|years|anos|ans|anni|Jahre|лет|年|년|年', 1.5],
    'pulso' => ['Latidos por minuto en reposo|Resting heart rate|Batimentos em repouso|Pouls au repos|Battiti a riposo|Ruhepuls|Пульс в покое|安静時の心拍数|안정 시 심박수|静息心率', 'lpm|bpm|bpm|bpm|bpm|S/min|уд/мин|回/分|회/분|次/分', 1.6],
];

/** Peligrosos para perros; `true` si además está bien documentado en gatos. */
const RH_TRIVIA_TOXICOS = [
    ['Chocolate|Chocolate|Chocolate|Chocolat|Cioccolato|Schokolade|Шоколад|チョコレート|초콜릿|巧克力', true],
    ['Uvas|Grapes|Uvas|Raisin|Uva|Weintrauben|Виноград|ぶどう|포도|葡萄', true],
    ['Pasas|Raisins|Uvas-passas|Raisins secs|Uvetta|Rosinen|Изюм|レーズン|건포도|葡萄干', true],
    ['Cebolla|Onion|Cebola|Oignon|Cipolla|Zwiebel|Лук|玉ねぎ|양파|洋葱', true],
    ['Ajo|Garlic|Alho|Ail|Aglio|Knoblauch|Чеснок|にんにく|마늘|大蒜', true],
    ['Puerro|Leek|Alho-poró|Poireau|Porro|Lauch|Лук-порей|長ねぎ|대파|大葱', true],
    ['Nueces de macadamia|Macadamia nuts|Macadâmia|Noix de macadamia|Noci di macadamia|Macadamianüsse|Макадамия|マカダミアナッツ|마카다미아|夏威夷果', false],
    ['Xilitol|Xylitol|Xilitol|Xylitol|Xilitolo|Xylit|Ксилит|キシリトール|자일리톨|木糖醇', false],
    ['Café|Coffee|Café|Café|Caffè|Kaffee|Кофе|コーヒー|커피|咖啡', true],
];
const RH_TRIVIA_APTOS = [
    'Zanahoria|Carrot|Cenoura|Carotte|Carota|Karotte|Морковь|にんじん|당근|胡萝卜',
    'Calabaza cocida|Cooked pumpkin|Abóbora cozida|Courge cuite|Zucca cotta|Gekochter Kürbis|Варёная тыква|ゆでたかぼちゃ|익힌 호박|熟南瓜',
    'Arándanos|Blueberries|Mirtilos|Myrtilles|Mirtilli|Heidelbeeren|Черника|ブルーベリー|블루베리|蓝莓',
    'Sandía sin semillas|Seedless watermelon|Melancia sem sementes|Pastèque sans pépins|Anguria senza semi|Kernlose Wassermelone|Арбуз без косточек|種なしスイカ|씨 없는 수박|无籽西瓜',
    'Banana|Banana|Banana|Banane|Banana|Banane|Банан|バナナ|바나나|香蕉',
    'Arroz cocido|Cooked rice|Arroz cozido|Riz cuit|Riso cotto|Gekochter Reis|Варёный рис|炊いたお米|익힌 쌀밥|熟米饭',
    'Pollo cocido sin hueso|Boneless cooked chicken|Frango cozido sem osso|Poulet cuit sans os|Pollo cotto senza ossa|Gekochtes Huhn ohne Knochen|Варёная курица без костей|骨なしのゆで鶏|뼈 없는 삶은 닭고기|去骨熟鸡肉',
    'Huevo cocido|Cooked egg|Ovo cozido|Œuf cuit|Uovo cotto|Gekochtes Ei|Варёное яйцо|ゆで卵|삶은 달걀|熟鸡蛋',
    'Chauchas cocidas|Cooked green beans|Vagem cozida|Haricots verts cuits|Fagiolini cotti|Gekochte grüne Bohnen|Варёная стручковая фасоль|ゆでたいんげん|익힌 껍질콩|熟四季豆',
    'Pepino|Cucumber|Pepino|Concombre|Cetriolo|Gurke|Огурец|きゅうり|오이|黄瓜',
];

const RH_TRIVIA_PLANTAS_TOXICAS = [
    'Lirio|Lily|Lírio|Lys|Giglio|Lilie|Лилия|ユリ|백합|百合',
    'Adelfa|Oleander|Espirradeira|Laurier-rose|Oleandro|Oleander|Олеандр|キョウチクトウ|협죽도|夹竹桃',
    'Tulipán|Tulip|Tulipa|Tulipe|Tulipano|Tulpe|Тюльпан|チューリップ|튤립|郁金香',
    'Dieffenbachia|Dieffenbachia|Comigo-ninguém-pode|Dieffenbachia|Dieffenbachia|Dieffenbachie|Диффенбахия|ディフェンバキア|디펜바키아|花叶万年青',
    'Potus|Pothos|Jiboia|Pothos|Pothos|Efeutute|Эпипремнум|ポトス|스킨답서스|绿萝',
    'Filodendro|Philodendron|Filodendro|Philodendron|Filodendro|Philodendron|Филодендрон|フィロデンドロン|필로덴드론|喜林芋',
    'Azalea|Azalea|Azaleia|Azalée|Azalea|Azalee|Азалия|ツツジ|진달래|杜鹃花',
    'Aloe vera|Aloe vera|Babosa|Aloe vera|Aloe vera|Aloe vera|Алоэ вера|アロエベラ|알로에 베라|芦荟',
];
const RH_TRIVIA_PLANTAS_APTAS = [
    'Lazo de amor|Spider plant|Clorofito|Chlorophytum|Falangio|Grünlilie|Хлорофитум|オリヅルラン|접란|吊兰',
    'Helecho de Boston|Boston fern|Samambaia-americana|Fougère de Boston|Felce di Boston|Schwertfarn|Нефролепис|ボストンファーン|보스턴고사리|波士顿蕨',
    'Palmera areca|Areca palm|Palmeira-areca|Palmier d’Arec|Palma areca|Goldfruchtpalme|Арека|アレカヤシ|아레카야자|散尾葵',
    'Violeta africana|African violet|Violeta-africana|Violette africaine|Violetta africana|Usambaraveilchen|Сенполия|セントポーリア|아프리칸 바이올렛|非洲紫罗兰',
    'Calathea|Calathea|Calateia|Calathea|Calathea|Korbmarante|Калатея|カラテア|칼라데아|竹芋',
    'Peperomia|Peperomia|Peperômia|Peperomia|Peperomia|Zwergpfeffer|Пеперомия|ペペロミア|페페로미아|豆瓣绿',
    'Orquídea Phalaenopsis|Moth orchid|Orquídea-borboleta|Orchidée Phalaenopsis|Orchidea Phalaenopsis|Schmetterlingsorchidee|Фаленопсис|コチョウラン|호접란|蝴蝶兰',
    'Echeveria|Echeveria|Echevéria|Echeveria|Echeveria|Echeverie|Эхеверия|エケベリア|에케베리아|石莲花',
];

const RH_TRIVIA_PAISES = [
    'JP' => 'Japón|Japan|Japão|Japon|Giappone|Japan|Япония|日本|일본|日本',
    'GB' => 'Reino Unido|United Kingdom|Reino Unido|Royaume-Uni|Regno Unito|Vereinigtes Königreich|Великобритания|イギリス|영국|英国',
    'DE' => 'Alemania|Germany|Alemanha|Allemagne|Germania|Deutschland|Германия|ドイツ|독일|德国',
    'CN' => 'China|China|China|Chine|Cina|China|Китай|中国|중국|中国',
    'RU' => 'Rusia|Russia|Rússia|Russie|Russia|Russland|Россия|ロシア|러시아|俄罗斯',
    'HU' => 'Hungría|Hungary|Hungria|Hongrie|Ungheria|Ungarn|Венгрия|ハンガリー|헝가리|匈牙利',
    'HR' => 'Croacia|Croatia|Croácia|Croatie|Croazia|Kroatien|Хорватия|クロアチア|크로아티아|克罗地亚',
    'CH' => 'Suiza|Switzerland|Suíça|Suisse|Svizzera|Schweiz|Швейцария|スイス|스위스|瑞士',
    'US' => 'Estados Unidos|United States|Estados Unidos|États-Unis|Stati Uniti|USA|США|アメリカ|미국|美国',
    'KR' => 'Corea del Sur|South Korea|Coreia do Sul|Corée du Sud|Corea del Sud|Südkorea|Южная Корея|韓国|대한민국|韩国',
    'TR' => 'Turquía|Turkey|Turquia|Turquie|Turchia|Türkei|Турция|トルコ|튀르키예|土耳其',
    'IT' => 'Italia|Italy|Itália|Italie|Italia|Italien|Италия|イタリア|이탈리아|意大利',
    'CA' => 'Canadá|Canada|Canadá|Canada|Canada|Kanada|Канада|カナダ|캐나다|加拿大',
];

const RH_TRIVIA_RAZAS = [
    ['JP', 'Akita|Akita|Akita|Akita|Akita|Akita|Акита|秋田犬|아키타|秋田犬'],
    ['JP', 'Shiba Inu|Shiba Inu|Shiba Inu|Shiba Inu|Shiba Inu|Shiba Inu|Сиба-ину|柴犬|시바견|柴犬'],
    ['GB', 'Beagle|Beagle|Beagle|Beagle|Beagle|Beagle|Бигль|ビーグル|비글|比格犬'],
    ['GB', 'Border Collie|Border Collie|Border Collie|Border Collie|Border Collie|Border Collie|Бордер-колли|ボーダー・コリー|보더콜리|边境牧羊犬'],
    ['GB', 'Whippet|Whippet|Whippet|Whippet|Whippet|Whippet|Уиппет|ウィペット|휘핏|惠比特犬'],
    ['DE', 'Rottweiler|Rottweiler|Rottweiler|Rottweiler|Rottweiler|Rottweiler|Ротвейлер|ロットワイラー|로트와일러|罗威纳犬'],
    ['DE', 'Dóberman|Dobermann|Dobermann|Dobermann|Dobermann|Dobermann|Доберман|ドーベルマン|도베르만|杜宾犬'],
    ['DE', 'Bóxer|Boxer|Boxer|Boxer|Boxer|Boxer|Боксёр|ボクサー|복서|拳师犬'],
    ['DE', 'Weimaraner|Weimaraner|Weimaraner|Braque de Weimar|Weimaraner|Weimaraner|Веймаранер|ワイマラナー|바이마라너|魏玛猎犬'],
    ['CN', 'Pug|Pug|Pug|Carlin|Carlino|Mops|Мопс|パグ|퍼그|巴哥犬'],
    ['CN', 'Chow Chow|Chow Chow|Chow Chow|Chow-chow|Chow Chow|Chow-Chow|Чау-чау|チャウチャウ|차우차우|松狮犬'],
    ['CN', 'Shar Pei|Shar Pei|Shar Pei|Shar-peï|Shar Pei|Shar-Pei|Шарпей|シャー・ペイ|샤페이|沙皮犬'],
    ['RU', 'Samoyedo|Samoyed|Samoieda|Samoyède|Samoiedo|Samojede|Самоед|サモエド|사모예드|萨摩耶犬'],
    ['RU', 'Borzoi|Borzoi|Borzoi|Barzoï|Borzoi|Barsoi|Борзая|ボルゾイ|보르조이|苏俄猎狼犬'],
    ['HU', 'Komondor|Komondor|Komondor|Komondor|Komondor|Komondor|Комондор|コモンドール|코몬도르|可蒙犬'],
    ['HU', 'Vizsla|Vizsla|Vizsla|Vizsla|Vizsla|Vizsla|Выжла|ビズラ|비즐라|维兹拉犬'],
    ['HU', 'Puli|Puli|Puli|Puli|Puli|Puli|Пули|プーリー|풀리|波利犬'],
    ['HR', 'Dálmata|Dalmatian|Dálmata|Dalmatien|Dalmata|Dalmatiner|Далматин|ダルメシアン|달마시안|斑点狗'],
    ['CH', 'San Bernardo|Saint Bernard|São Bernardo|Saint-bernard|San Bernardo|Bernhardiner|Сенбернар|セント・バーナード|세인트버나드|圣伯纳犬'],
    ['US', 'Boston Terrier|Boston Terrier|Boston Terrier|Boston-terrier|Boston Terrier|Boston Terrier|Бостон-терьер|ボストン・テリア|보스턴테리어|波士顿梗'],
    ['US', 'Maine Coon|Maine Coon|Maine Coon|Maine coon|Maine Coon|Maine Coon|Мейн-кун|メインクーン|메인쿤|缅因猫'],
    ['US', 'Ragdoll|Ragdoll|Ragdoll|Ragdoll|Ragdoll|Ragdoll|Рэгдолл|ラグドール|랙돌|布偶猫'],
    ['KR', 'Jindo|Jindo|Jindo|Jindo|Jindo|Jindo|Чиндо|珍島犬|진돗개|珍岛犬'],
    ['TR', 'Kangal|Kangal|Kangal|Kangal|Kangal|Kangal|Кангал|カンガール|캉갈|坎高犬'],
    ['IT', 'Cane Corso|Cane Corso|Cane Corso|Cane Corso|Cane Corso|Cane Corso|Кане-корсо|カネ・コルソ|카네코르소|卡斯罗犬'],
    ['CA', 'Sphynx|Sphynx|Sphynx|Sphynx|Sphynx|Sphynx|Сфинкс|スフィンクス|스핑크스|斯芬克斯猫'],
];

/**
 * Pares [verdadera, falsa] sobre el mismo tema y de largo parecido: la falsa es
 * la verdadera con un detalle cambiado. Así no se adivina por el tamaño.
 */
const RH_TRIVIA_AFIRMACIONES = [
    ['Los gatos necesitan taurina en la dieta|Cats need taurine in their diet|Os gatos precisam de taurina na dieta|Les chats ont besoin de taurine|I gatti hanno bisogno di taurina|Katzen brauchen Taurin im Futter|Кошкам нужен таурин в рационе|猫の食事にはタウリンが必要|고양이 먹이에는 타우린이 필요하다|猫的饮食中需要牛磺酸',
     'Los gatos viven sanos con dieta vegana|Cats stay healthy on a vegan diet|Os gatos ficam bem com dieta vegana|Les chats vont bien en régime végan|I gatti stanno bene con dieta vegana|Katzen bleiben vegan ernährt gesund|Кошкам подходит веганский рацион|猫は完全菜食でも健康に育つ|고양이는 채식만 해도 건강하다|猫只吃素食也能保持健康'],
    ['Al conejo le crecen los dientes toda la vida|A rabbit’s teeth never stop growing|Os dentes do coelho crescem sempre|Les dents du lapin poussent toute la vie|I denti del coniglio crescono sempre|Kaninchenzähne wachsen lebenslang|Зубы кролика растут всю жизнь|ウサギの歯は一生伸び続ける|토끼 이빨은 평생 자란다|兔子的牙齿终生生长',
     'Al perro le crecen los dientes toda la vida|A dog’s teeth never stop growing|Os dentes do cachorro crescem sempre|Les dents du chien poussent toute la vie|I denti del cane crescono sempre|Hundezähne wachsen lebenslang|Зубы собаки растут всю жизнь|犬の歯は一生伸び続ける|개 이빨은 평생 자란다|狗的牙齿终生生长'],
    ['El cobayo debe comer vitamina C a diario|Guinea pigs need vitamin C every day|O porquinho-da-índia precisa de vitamina C|Le cochon d’Inde a besoin de vitamine C|Il porcellino d’India ha bisogno di vitamina C|Meerschweinchen brauchen täglich Vitamin C|Морской свинке нужен витамин C в корме|モルモットは毎日ビタミンCが必要|기니피그는 매일 비타민 C가 필요하다|豚鼠每天都需要维生素C',
     'El gato debe comer vitamina C a diario|Cats need extra vitamin C every day|O gato precisa de vitamina C todo dia|Le chat a besoin de vitamine C chaque jour|Il gatto ha bisogno di vitamina C ogni giorno|Katzen brauchen täglich Vitamin C|Кошке каждый день нужен витамин C|猫は毎日ビタミンCの補給が必要|고양이는 매일 비타민 C를 먹어야 한다|猫每天都需要补充维生素C'],
    ['Los perros bajan su temperatura jadeando|Dogs cool down mainly by panting|Os cães se refrescam ofegando|Les chiens se rafraîchissent en haletant|I cani si rinfrescano ansimando|Hunde kühlen sich durch Hecheln ab|Собаки охлаждаются частым дыханием|犬は主にあえいで体温を下げる|개는 헐떡이며 체온을 낮춘다|狗主要靠喘气来散热',
     'Los perros bajan su temperatura sudando el lomo|Dogs cool down by sweating on their backs|Os cães se refrescam suando pelas costas|Les chiens se rafraîchissent en suant du dos|I cani si rinfrescano sudando dal dorso|Hunde kühlen sich durch Rückenschweiß ab|Собаки охлаждаются, потея спиной|犬は主に背中の汗で体温を下げる|개는 등으로 땀을 흘려 체온을 낮춘다|狗主要靠背部出汗来散热'],
    ['Los perros de hocico chato sufren más el calor|Flat-faced dogs suffer more in the heat|Cães de focinho curto sofrem mais com o calor|Les chiens à museau plat craignent plus la chaleur|I cani dal muso piatto soffrono di più il caldo|Kurznasige Hunde leiden stärker unter Hitze|Короткомордые собаки хуже переносят жару|鼻の短い犬は暑さに弱い|주둥이가 짧은 개는 더위에 약하다|短鼻犬更怕热',
     'Los perros de hocico largo sufren más el calor|Long-nosed dogs suffer more in the heat|Cães de focinho longo sofrem mais com o calor|Les chiens à museau long craignent plus la chaleur|I cani dal muso lungo soffrono di più il caldo|Langnasige Hunde leiden stärker unter Hitze|Длинномордые собаки хуже переносят жару|鼻の長い犬は暑さに弱い|주둥이가 긴 개는 더위에 약하다|长鼻犬更怕热'],
    ['El paracetamol es tóxico para los gatos|Paracetamol is toxic to cats|O paracetamol é tóxico para gatos|Le paracétamol est toxique pour les chats|Il paracetamolo è tossico per i gatti|Paracetamol ist giftig für Katzen|Парацетамол ядовит для кошек|アセトアミノフェンは猫に有毒|아세트아미노펜은 고양이에게 독이다|对乙酰氨基酚对猫有毒',
     'El paracetamol es seguro para los gatos|Paracetamol is safe for cats|O paracetamol é seguro para gatos|Le paracétamol est sans danger pour les chats|Il paracetamolo è sicuro per i gatti|Paracetamol ist sicher für Katzen|Парацетамол безопасен для кошек|アセトアミノフェンは猫に安全|아세트아미노펜은 고양이에게 안전하다|对乙酰氨基酚对猫很安全'],
    ['La rabia puede pasar de perros a personas|Rabies can pass from dogs to people|A raiva pode passar de cães a pessoas|La rage peut passer du chien à l’humain|La rabbia può passare dal cane all’uomo|Tollwut kann vom Hund auf Menschen übergehen|Бешенство передаётся от собаки человеку|狂犬病は犬から人にうつる|광견병은 개에게서 사람으로 옮는다|狂犬病会由狗传给人',
     'El moquillo puede pasar de perros a personas|Distemper can pass from dogs to people|A cinomose pode passar de cães a pessoas|La maladie de Carré peut passer à l’humain|Il cimurro può passare dal cane all’uomo|Staupe kann vom Hund auf Menschen übergehen|Чума плотоядных передаётся человеку|犬ジステンパーは犬から人にうつる|개 홍역은 개에게서 사람으로 옮는다|犬瘟热会由狗传给人'],
    ['Los gatos caminan apoyando sólo los dedos|Cats walk on their toes|Os gatos andam apoiando só os dedos|Les chats marchent sur les doigts|I gatti camminano sulle dita|Katzen laufen auf den Zehen|Кошки ходят на пальцах|猫はつま先立ちで歩く|고양이는 발가락으로 걷는다|猫用脚趾着地行走',
     'Los gatos caminan apoyando todo el talón|Cats walk on the whole sole|Os gatos andam apoiando o calcanhar|Les chats marchent sur les talons|I gatti camminano sui talloni|Katzen laufen auf den Fersen|Кошки ходят на пятках|猫はかかとをつけて歩く|고양이는 발꿈치로 걷는다|猫用脚跟着地行走'],
    ['El conejo necesita heno todos los días|Rabbits need hay every day|O coelho precisa de feno todos os dias|Le lapin a besoin de foin chaque jour|Il coniglio ha bisogno di fieno ogni giorno|Kaninchen brauchen täglich Heu|Кролику каждый день нужно сено|ウサギには毎日干し草が必要|토끼는 매일 건초가 필요하다|兔子每天都需要干草',
     'El hurón necesita heno todos los días|Ferrets need hay every day|O furão precisa de feno todos os dias|Le furet a besoin de foin chaque jour|Il furetto ha bisogno di fieno ogni giorno|Frettchen brauchen täglich Heu|Хорьку каждый день нужно сено|フェレットには毎日干し草が必要|페럿은 매일 건초가 필요하다|雪貂每天都需要干草'],
    ['Muchos gatos adultos digieren mal la leche|Many adult cats digest milk poorly|Muitos gatos adultos digerem mal o leite|Beaucoup de chats adultes digèrent mal le lait|Molti gatti adulti digeriscono male il latte|Viele erwachsene Katzen vertragen Milch schlecht|Многие взрослые кошки плохо усваивают молоко|多くの成猫は牛乳をうまく消化できない|많은 성묘는 우유를 잘 소화하지 못한다|许多成年猫不易消化牛奶',
     'Todos los gatos adultos digieren bien la leche|All adult cats digest milk well|Todos os gatos adultos digerem bem o leite|Tous les chats adultes digèrent bien le lait|Tutti i gatti adulti digeriscono bene il latte|Alle erwachsenen Katzen vertragen Milch gut|Все взрослые кошки хорошо усваивают молоко|すべての成猫は牛乳をよく消化できる|모든 성묘는 우유를 잘 소화한다|所有成年猫都能很好消化牛奶'],
    ['Los perros distinguen el azul del amarillo|Dogs can tell blue from yellow|Os cães distinguem azul de amarelo|Les chiens distinguent le bleu du jaune|I cani distinguono il blu dal giallo|Hunde unterscheiden Blau und Gelb|Собаки различают синий и жёлтый|犬は青と黄色を見分けられる|개는 파란색과 노란색을 구별한다|狗能分辨蓝色和黄色',
     'Los perros ven todo en blanco y negro|Dogs see only in black and white|Os cães veem tudo em preto e branco|Les chiens voient tout en noir et blanc|I cani vedono tutto in bianco e nero|Hunde sehen nur Schwarz und Weiß|Собаки видят мир чёрно-белым|犬は白黒でしか見えない|개는 흑백으로만 본다|狗只能看到黑白两色'],
    ['La garrapata adulta es un arácnido de 8 patas|Adult ticks are arachnids with 8 legs|O carrapato adulto é um aracnídeo de 8 patas|La tique adulte est un arachnide à 8 pattes|La zecca adulta è un aracnide a 8 zampe|Erwachsene Zecken sind Spinnentiere mit 8 Beinen|Взрослый клещ — паукообразное с 8 ногами|成虫のマダニは8本脚のクモの仲間|다 자란 진드기는 다리 8개인 거미류다|成年蜱虫是有8条腿的蛛形动物',
     'La garrapata adulta es un insecto de 6 patas|Adult ticks are insects with 6 legs|O carrapato adulto é um inseto de 6 patas|La tique adulte est un insecte à 6 pattes|La zecca adulta è un insetto a 6 zampe|Erwachsene Zecken sind Insekten mit 6 Beinen|Взрослый клещ — насекомое с 6 ногами|成虫のマダニは6本脚の昆虫|다 자란 진드기는 다리 6개인 곤충이다|成年蜱虫是有6条腿的昆虫'],
    ['El microchip identifica, pero no rastrea|A microchip identifies but can’t track|O microchip identifica, mas não rastreia|La puce identifie mais ne localise pas|Il microchip identifica ma non localizza|Der Mikrochip identifiziert, ortet aber nicht|Микрочип опознаёт, но не отслеживает|マイクロチップは識別用で追跡はできない|마이크로칩은 식별만 하고 추적은 못 한다|芯片只能识别身份，不能定位',
     'El microchip muestra dónde está por GPS|A microchip shows location by GPS|O microchip mostra onde está por GPS|La puce indique la position par GPS|Il microchip mostra la posizione via GPS|Der Mikrochip zeigt den Standort per GPS|Микрочип показывает место по GPS|マイクロチップはGPSで居場所を示す|마이크로칩은 GPS로 위치를 알려 준다|芯片可以通过GPS显示位置'],
    ['Los gatos no perciben el sabor dulce|Cats can’t taste sweetness|Os gatos não sentem o sabor doce|Les chats ne perçoivent pas le sucré|I gatti non sentono il sapore dolce|Katzen schmecken nichts Süßes|Кошки не чувствуют сладкого вкуса|猫は甘みを感じない|고양이는 단맛을 느끼지 못한다|猫尝不出甜味',
     'Los gatos no perciben el sabor amargo|Cats can’t taste bitterness|Os gatos não sentem o sabor amargo|Les chats ne perçoivent pas l’amer|I gatti non sentono il sapore amaro|Katzen schmecken nichts Bitteres|Кошки не чувствуют горького вкуса|猫は苦みを感じない|고양이는 쓴맛을 느끼지 못한다|猫尝不出苦味'],
    ['El mosquito transmite el gusano del corazón|Mosquitoes spread heartworm|O mosquito transmite o verme do coração|Le moustique transmet le ver du cœur|La zanzara trasmette la filaria del cuore|Mücken übertragen Herzwürmer|Комары переносят сердечных червей|フィラリアは蚊がうつす|모기가 심장사상충을 옮긴다|蚊子传播心丝虫',
     'La pulga transmite el gusano del corazón|Fleas spread heartworm|A pulga transmite o verme do coração|La puce transmet le ver du cœur|La pulce trasmette la filaria del cuore|Flöhe übertragen Herzwürmer|Блохи переносят сердечных червей|フィラリアはノミがうつす|벼룩이 심장사상충을 옮긴다|跳蚤传播心丝虫'],
    ['Los gatitos nacen con los ojos cerrados|Kittens are born with closed eyes|Os gatinhos nascem de olhos fechados|Les chatons naissent les yeux fermés|I gattini nascono con gli occhi chiusi|Kätzchen kommen blind zur Welt|Котята рождаются с закрытыми глазами|子猫は目を閉じて生まれる|새끼 고양이는 눈을 감고 태어난다|小猫出生时眼睛是闭着的',
     'Los potrillos nacen con los ojos cerrados|Foals are born with closed eyes|Os potros nascem de olhos fechados|Les poulains naissent les yeux fermés|I puledri nascono con gli occhi chiusi|Fohlen kommen blind zur Welt|Жеребята рождаются с закрытыми глазами|子馬は目を閉じて生まれる|망아지는 눈을 감고 태어난다|小马出生时眼睛是闭着的'],
];

/** Los enunciados. {A} animal, {M} medida, {X} dato. */
const RH_TRIVIA_TEXTOS = [
    'valor' => '{A} · {M}: ¿cuál es el valor típico?|{A} · {M}: what is the typical value?|{A} · {M}: qual é o valor típico?|{A} · {M} : quelle est la valeur typique ?|{A} · {M}: qual è il valore tipico?|{A} · {M}: Was ist der typische Wert?|{A} · {M}: какое значение обычно?|{A}・{M}：標準的な値は？|{A} · {M}: 보통 얼마일까요?|{A} · {M}：通常是多少？',
    'mayor' => '{M}: ¿en qué animal es mayor?|{M}: which animal has the highest?|{M}: em qual animal é maior?|{M} : chez quel animal est-ce le plus élevé ?|{M}: in quale animale è maggiore?|{M}: Bei welchem Tier ist der Wert am höchsten?|{M}: у какого животного больше?|{M}：いちばん大きいのは？|{M}: 가장 큰 동물은?|{M}：哪种动物最高？',
    'menor' => '{M}: ¿en qué animal es menor?|{M}: which animal has the lowest?|{M}: em qual animal é menor?|{M} : chez quel animal est-ce le plus faible ?|{M}: in quale animale è minore?|{M}: Bei welchem Tier ist der Wert am niedrigsten?|{M}: у какого животного меньше?|{M}：いちばん小さいのは？|{M}: 가장 작은 동물은?|{M}：哪种动物最低？',
    'orden' => '{M}: ¿cuál es el orden de menor a mayor?|{M}: which order goes from lowest to highest?|{M}: qual é a ordem do menor para o maior?|{M} : quel est l’ordre croissant ?|{M}: qual è l’ordine dal minore al maggiore?|{M}: Welche Reihenfolge ist aufsteigend richtig?|{M}: какой порядок от меньшего к большему?|{M}：小さい順に正しいのは？|{M}: 작은 것부터 바르게 나열한 것은?|{M}：从低到高的正确顺序是？',
    'clase' => 'Grupo: {X}. ¿Qué animal pertenece?|Group: {X}. Which animal belongs?|Grupo: {X}. Qual animal pertence?|Groupe : {X}. Quel animal en fait partie ?|Gruppo: {X}. Quale animale ne fa parte?|Gruppe: {X}. Welches Tier gehört dazu?|Группа: {X}. Какое животное к ней относится?|分類：{X}。あてはまる動物は？|분류: {X}. 해당하는 동물은?|类别：{X}。哪种动物属于此类？',
    'dieta' => 'Alimentación: {X}. ¿Qué animal es?|Diet: {X}. Which animal is it?|Alimentação: {X}. Qual animal é?|Régime : {X}. De quel animal s’agit-il ?|Alimentazione: {X}. Quale animale è?|Ernährung: {X}. Welches Tier ist es?|Питание: {X}. Какое это животное?|食性：{X}。あてはまる動物は？|식성: {X}. 해당하는 동물은?|食性：{X}。是哪种动物？',
    'toxPerro' => '¿Cuál es tóxico para los perros?|Which one is toxic to dogs?|Qual é tóxico para cães?|Lequel est toxique pour les chiens ?|Quale è tossico per i cani?|Was ist giftig für Hunde?|Что ядовито для собак?|犬に有毒なのは？|개에게 독이 되는 것은?|哪一种对狗有毒？',
    'toxGato' => '¿Cuál es tóxico para los gatos?|Which one is toxic to cats?|Qual é tóxico para gatos?|Lequel est toxique pour les chats ?|Quale è tossico per i gatti?|Was ist giftig für Katzen?|Что ядовито для кошек?|猫に有毒なのは？|고양이에게 독이 되는 것은?|哪一种对猫有毒？',
    'aptoPerro' => '¿Cuál puede comer un perro, solo y en poca cantidad?|Which can a dog eat, plain and in small amounts?|Qual um cão pode comer, puro e em pouca quantidade?|Lequel un chien peut-il manger, nature et en petite quantité ?|Quale può mangiare un cane, da solo e in piccole quantità?|Was darf ein Hund pur und in kleinen Mengen fressen?|Что собаке можно в чистом виде и понемногу?|犬が味付けなしで少量なら食べてよいのは？|개가 양념 없이 조금 먹어도 되는 것은?|狗可以少量吃的（无调味）是哪种？',
    'plantaTox' => '¿Qué planta es peligrosa para los gatos?|Which plant is dangerous to cats?|Qual planta é perigosa para gatos?|Quelle plante est dangereuse pour les chats ?|Quale pianta è pericolosa per i gatti?|Welche Pflanze ist für Katzen gefährlich?|Какое растение опасно для кошек?|猫に危険な植物は？|고양이에게 위험한 식물은?|哪种植物对猫有危险？',
    'plantaApta' => '¿Qué planta no es tóxica para los gatos?|Which plant is non-toxic to cats?|Qual planta não é tóxica para gatos?|Quelle plante n’est pas toxique pour les chats ?|Quale pianta non è tossica per i gatti?|Welche Pflanze ist für Katzen ungiftig?|Какое растение не ядовито для кошек?|猫に無毒な植物は？|고양이에게 독성이 없는 식물은?|哪种植物对猫无毒？',
    'origen' => 'Raza: {X}. ¿De qué país es originaria?|Breed: {X}. Which country does it come from?|Raça: {X}. De que país ela vem?|Race : {X}. De quel pays vient-elle ?|Razza: {X}. Di quale paese è originaria?|Rasse: {X}. Aus welchem Land stammt sie?|Порода: {X}. Из какой она страны?|品種：{X}。原産国は？|품종: {X}. 원산지는?|品种：{X}。原产于哪个国家？',
    'raza' => 'País de origen: {X}. ¿Qué raza es?|Country of origin: {X}. Which breed is it?|País de origem: {X}. Qual é a raça?|Pays d’origine : {X}. Quelle est la race ?|Paese d’origine: {X}. Quale razza è?|Ursprungsland: {X}. Welche Rasse ist es?|Страна происхождения: {X}. Какая это порода?|原産国：{X}。あてはまる品種は？|원산지: {X}. 해당하는 품종은?|原产国：{X}。是哪个品种？',
    'temp' => '{A} · Temperatura corporal: ¿cuál es normal en un adulto sano?|{A} · Body temperature: which is normal in a healthy adult?|{A} · Temperatura corporal: qual é normal em um adulto saudável?|{A} · Température corporelle : laquelle est normale chez un adulte sain ?|{A} · Temperatura corporea: quale è normale in un adulto sano?|{A} · Körpertemperatur: Welche ist bei gesunden Erwachsenen normal?|{A} · Температура тела: какая нормальна для здорового взрослого?|{A}・体温：健康な成体の平熱は？|{A} · 체온: 건강한 성체의 정상 체온은?|{A} · 体温：健康成年个体的正常值是？',
    'agua' => 'Un perro toma unos 50 ml de agua por kilo al día. ¿Cuánto si pesa {X} kg?|A dog drinks about 50 ml of water per kilo a day. How much at {X} kg?|Um cão bebe uns 50 ml de água por quilo ao dia. Quanto se pesa {X} kg?|Un chien boit environ 50 ml d’eau par kilo et par jour. Combien s’il pèse {X} kg ?|Un cane beve circa 50 ml d’acqua per chilo al giorno. Quanto se pesa {X} kg?|Ein Hund trinkt etwa 50 ml Wasser pro Kilo am Tag. Wie viel bei {X} kg?|Собака пьёт около 50 мл воды на кг в день. Сколько при весе {X} кг?|犬は1日に体重1kgあたり約50mlの水を飲みます。{X}kgなら？|개는 하루에 1kg당 물 약 50ml를 마십니다. {X}kg이면?|狗每天每公斤约喝50毫升水。体重{X}公斤要喝多少？',
    'cierta' => '¿Qué afirmación es verdadera?|Which statement is true?|Qual afirmação é verdadeira?|Quelle affirmation est vraie ?|Quale affermazione è vera?|Welche Aussage ist wahr?|Какое утверждение верно?|正しいのはどれ？|맞는 설명은?|哪种说法是正确的？',
    'falsa' => '¿Qué afirmación es falsa?|Which statement is false?|Qual afirmação é falsa?|Quelle affirmation est fausse ?|Quale affermazione è falsa?|Welche Aussage ist falsch?|Какое утверждение неверно?|まちがっているのはどれ？|틀린 설명은?|哪种说法是错误的？',
    'enRealidad' => 'En realidad|Actually|Na verdade|En réalité|In realtà|Tatsächlich|На самом деле|正しくは|사실은|实际上',
    'toxicos' => 'Peligroso|Dangerous|Perigoso|Dangereux|Pericoloso|Gefährlich|Опасно|危険|위험|危险',
    'normal' => 'Rango normal|Normal range|Faixa normal|Plage normale|Intervallo normale|Normalbereich|Норма|正常範囲|정상 범위|正常范围',
];
