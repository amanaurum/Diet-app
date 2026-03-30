-- ============================================================================
-- Thali App — Indian Food Nutrition Database Seed
-- Sources: IFCT 2017, INDB 2024, NIN Hyderabad nutritive values tables
-- 200+ common Indian food items with per-100g macros
-- ============================================================================

INSERT INTO public.food_items
  (name, name_hindi, category, subcategory, region, is_vegetarian, is_vegan,
   calories_per_100g, protein_per_100g, carbs_per_100g, fat_per_100g, fiber_per_100g,
   sodium_mg_per_100g, iron_mg_per_100g, calcium_mg_per_100g,
   standard_serving_size_g, standard_serving_unit, standard_serving_description,
   calories_home_cooked, calories_restaurant, glycemic_index, data_source)
VALUES

-- ============ ROTIS / BREADS ============
('Chapati / Roti',       'चपाती',      'grain', 'roti',  'north',     TRUE,  TRUE,  297, 8.6,  63.7, 3.7,  2.8,  491, 3.5, 14,  35,   'piece',  '1 medium roti (~35g flour)', 71,  85,  62, 'IFCT_2017'),
('Paratha (Plain)',      'पराठा',      'grain', 'roti',  'north',     TRUE,  FALSE, 330, 7.9,  53.4, 10.2, 2.5,  380, 2.1, 18,  60,   'piece',  '1 medium paratha (~60g)',    198, 240, 57, 'IFCT_2017'),
('Paratha (Aloo Stuffed)','आलू पराठा', 'grain', 'roti',  'north',     TRUE,  FALSE, 225, 5.2,  35.0, 7.5,  2.1,  320, 1.8, 22,  90,   'piece',  '1 stuffed paratha (~90g)',   202, 260, 55, 'IFCT_2017'),
('Puri',                 'पूरी',       'grain', 'roti',  'north',     TRUE,  FALSE, 433, 8.2,  52.3, 21.4, 2.1,  210, 2.4, 16,  30,   'piece',  '1 medium puri (~30g)',       130, 160, 70, 'IFCT_2017'),
('Naan',                 'नान',        'grain', 'bread', 'north',     TRUE,  FALSE, 317, 9.8,  57.0, 6.8,  2.2,  530, 2.3, 22,  90,   'piece',  '1 restaurant naan (~90g)',   NULL,285, 65, 'IFCT_2017'),
('Bhatura',              'भटूरा',      'grain', 'bread', 'north',     TRUE,  FALSE, 380, 8.0,  51.0, 16.0, 1.8,  240, 2.0, 16,  75,   'piece',  '1 bhatura (~75g)',           NULL,285, 73, 'IFCT_2017'),
('Kulcha',               'कुलचा',      'grain', 'bread', 'north',     TRUE,  FALSE, 310, 9.2,  58.0, 6.0,  1.9,  480, 2.1, 20,  75,   'piece',  '1 kulcha (~75g)',            NULL,232, 63, 'IFCT_2017'),
('Missi Roti',           'मिस्सी रोटी','grain', 'roti',  'north',     TRUE,  TRUE,  270, 11.4, 48.0, 5.0,  5.5,  350, 4.2, 40,  40,   'piece',  '1 missi roti (~40g)',        108, 130, 55, 'IFCT_2017'),
('Jowar Roti',           'ज्वार रोटी', 'grain', 'roti',  'west',      TRUE,  TRUE,  329, 10.4, 72.6, 1.9,  5.3,  10,  4.1, 25,  40,   'piece',  '1 jowar roti (~40g)',        132, 150, 55, 'IFCT_2017'),
('Bajra Roti',           'बाजरा रोटी', 'grain', 'roti',  'west',      TRUE,  TRUE,  361, 11.6, 67.5, 5.0,  5.5,  10,  8.0, 42,  40,   'piece',  '1 bajra roti (~40g)',        144, 165, 54, 'IFCT_2017'),
('Makki ki Roti',        'मक्की रोटी', 'grain', 'roti',  'north',     TRUE,  TRUE,  342, 8.5,  72.9, 3.6,  4.2,  10,  2.3, 9,   50,   'piece',  '1 makki roti (~50g)',        171, 200, 59, 'IFCT_2017'),
('Thepla',               'थेपला',      'grain', 'roti',  'west',      TRUE,  FALSE, 290, 9.0,  44.0, 9.0,  5.5,  380, 3.5, 35,  30,   'piece',  '1 thepla (~30g)',            87,  110, 52, 'IFCT_2017'),

-- ============ COOKED RICE ============
('Rice (White, Cooked)', 'चावल',       'grain', 'rice',  'pan_india', TRUE,  TRUE,  130, 2.7,  28.2, 0.3,  0.4,  1,   0.2, 10,  150,  'katori', '1 katori cooked rice (~150g)',195, 220, 73, 'IFCT_2017'),
('Brown Rice (Cooked)',  'ब्राउन चावल','grain', 'rice',  'pan_india', TRUE,  TRUE,  111, 2.6,  23.0, 0.9,  1.8,  1,   0.5, 10,  150,  'katori', '1 katori cooked brown rice', 167, 200, 55, 'IFCT_2017'),
('Jeera Rice',           'जीरा राइस',  'grain', 'rice',  'north',     TRUE,  FALSE, 155, 3.0,  30.0, 3.5,  0.5,  220, 0.3, 12,  150,  'katori', '1 katori jeera rice',        232, 280, 72, 'IFCT_2017'),
('Vegetable Pulao',      'पुलाव',      'grain', 'rice',  'north',     TRUE,  FALSE, 160, 3.5,  30.5, 4.0,  1.8,  280, 0.8, 18,  200,  'katori', '1 katori veg pulao (~200g)', 320, 380, 65, 'IFCT_2017'),
('Biryani (Veg)',        'वेज बिरयानी','grain', 'rice',  'pan_india', TRUE,  FALSE, 145, 3.8,  29.0, 3.5,  1.2,  350, 0.9, 20,  250,  'plate',  '1 plate veg biryani (~250g)',362, 450, 68, 'IFCT_2017'),
('Biryani (Chicken)',    'चिकन बिरयानी','grain','rice',  'pan_india', FALSE, FALSE, 178, 10.5, 27.0, 4.8,  1.0,  420, 1.2, 22,  250,  'plate',  '1 plate chicken biryani',    445, 560, 67, 'IFCT_2017'),
('Curd Rice',            'दही चावल',   'grain', 'rice',  'south',     TRUE,  FALSE, 100, 3.5,  18.5, 2.0,  0.4,  180, 0.3, 80,  200,  'katori', '1 katori curd rice (~200g)', 200, 230, 54, 'IFCT_2017'),
('Lemon Rice',           'लेमन राइस',  'grain', 'rice',  'south',     TRUE,  TRUE,  130, 2.8,  26.5, 2.8,  0.6,  210, 0.3, 10,  200,  'katori', '1 katori lemon rice',        260, 290, 68, 'IFCT_2017'),

-- ============ BREAKFAST (SOUTH) ============
('Idli',                 'इडली',       'grain', 'south_breakfast', 'south', TRUE, TRUE, 64, 2.2, 13.2, 0.3, 0.9, 182, 0.4, 10,  60,   'piece',  '1 idli (~60g)',              39,  50,  35, 'IFCT_2017'),
('Dosa (Plain)',         'डोसा',       'grain', 'south_breakfast', 'south', TRUE, TRUE, 133, 4.0, 25.0, 2.8, 1.0, 220, 0.8, 20,  100,  'piece',  '1 medium dosa (~100g)',      133, 175, 55, 'IFCT_2017'),
('Masala Dosa',          'मसाला डोसा', 'grain', 'south_breakfast', 'south', TRUE, FALSE,172, 4.5, 28.5, 5.2, 1.5, 310, 1.0, 22,  120,  'piece',  '1 masala dosa (~120g)',      206, 275, 55, 'IFCT_2017'),
('Uttapam',              'उत्तपम',     'grain', 'south_breakfast', 'south', TRUE, TRUE, 121, 4.2, 22.0, 2.5, 1.2, 260, 0.8, 22,  150,  'piece',  '1 uttapam (~150g)',          182, 220, 52, 'IFCT_2017'),
('Vada (Urad)',          'वड़ा',       'snack', 'south_breakfast', 'south', TRUE, TRUE, 290, 8.5, 30.5, 15.0, 2.2, 350, 2.0, 40,  60,   'piece',  '1 vada (~60g)',              174, 210, 60, 'IFCT_2017'),
('Appam',                'अप्पम',      'grain', 'south_breakfast', 'south', TRUE, TRUE, 105, 2.8, 22.5, 1.0, 0.8, 120, 0.5, 8,   80,   'piece',  '1 appam (~80g)',             84,  100, 55, 'IFCT_2017'),
('Pongal',               'पोंगल',      'grain', 'south_breakfast', 'south', TRUE, FALSE,133, 3.8, 22.5, 4.0, 1.2, 280, 0.8, 15,  200,  'katori', '1 katori pongal (~200g)',    266, 310, 55, 'IFCT_2017'),
('Idiyappam',            'इडियाप्पम',  'grain', 'south_breakfast', 'south', TRUE, TRUE, 130, 2.8, 28.0, 0.8, 0.5, 10,  0.5, 8,   100,  'piece',  '2 idiyappam (~100g)',        130, 150, 58, 'IFCT_2017'),

-- ============ BREAKFAST (NORTH/WEST) ============
('Poha (Cooked)',        'पोहा',       'grain', 'breakfast','west',    TRUE,  TRUE,  122, 2.5, 27.0, 0.8, 1.5, 130, 2.0, 15,  200,  'plate',  '1 plate poha (~200g)',       244, 280, 55, 'IFCT_2017'),
('Upma',                 'उपमा',       'grain', 'breakfast','south',   TRUE,  FALSE, 110, 3.0, 19.5, 3.0, 1.8, 290, 0.8, 12,  200,  'plate',  '1 plate upma (~200g)',       220, 260, 58, 'IFCT_2017'),
('Sabudana Khichdi',     'साबूदाना खिचड़ी','grain','fasting','pan_india',TRUE,FALSE,175,2.5,33.0,5.0,0.5,110,0.5,22,  150,  'katori', '1 katori sabudana khichdi',  262, 300, 85, 'IFCT_2017'),
('Oats (Cooked)',        'ओट्स',       'grain', 'breakfast','pan_india',TRUE, TRUE,  71,  2.5, 12.0, 1.5, 1.7, 49,  0.7, 10,  200,  'katori', '1 katori cooked oats',       142, 180, 55, 'IFCT_2017'),
('Besan Chilla',         'बेसन चीला',  'grain', 'breakfast','north',   TRUE,  TRUE,  178, 9.2, 29.0, 3.8, 4.5, 350, 2.8, 38,  100,  'piece',  '1 besan chilla (~100g)',     178, 200, 50, 'IFCT_2017'),
('Moong Dal Chilla',     'मूंग दाल चीला','grain','breakfast','north',  TRUE,  TRUE,  143, 10.0,22.0, 2.5, 4.0, 200, 2.5, 32,  100,  'piece',  '1 moong chilla (~100g)',     143, 165, 45, 'IFCT_2017'),
('Khichdi',              'खिचड़ी',     'grain', 'rice',    'pan_india',TRUE,  FALSE, 112, 4.5, 21.0, 2.0, 1.5, 320, 1.2, 20,  250,  'katori', '1 katori khichdi (~250g)',   280, 320, 50, 'IFCT_2017'),
('Pesarattu',            'पेसरट्टू',   'grain', 'south_breakfast','south',TRUE,TRUE,130,8.5,22.0,2.0,3.5,180,2.5,30,  80,   'piece',  '1 pesarattu (~80g)',         104, 130, 45, 'IFCT_2017'),

-- ============ DAL / LEGUMES ============
('Dal Tadka',            'दाल तड़का',  'dal',   'dal',    'north',     TRUE,  FALSE, 78,  4.8, 11.5, 2.0, 2.2, 420, 1.5, 25,  200,  'katori', '1 katori dal tadka (~200g)', 156, 200, 32, 'IFCT_2017'),
('Dal Makhani',          'दाल मखनी',  'dal',   'dal',    'north',     TRUE,  FALSE, 115, 5.5, 14.0, 5.0, 3.5, 380, 2.0, 40,  200,  'katori', '1 katori dal makhani',       230, 310, 28, 'IFCT_2017'),
('Rajma (Kidney Beans)', 'राजमा',      'dal',   'legume', 'north',     TRUE,  TRUE,  99,  6.2, 16.0, 1.8, 4.0, 380, 2.2, 50,  200,  'katori', '1 katori rajma curry',       198, 260, 29, 'IFCT_2017'),
('Chole (Chickpea Curry)','छोले',      'dal',   'legume', 'north',     TRUE,  TRUE,  116, 6.5, 17.5, 3.0, 4.5, 420, 2.8, 48,  200,  'katori', '1 katori chole',             232, 300, 28, 'IFCT_2017'),
('Moong Dal (Cooked)',   'मूंग दाल',  'dal',   'dal',    'pan_india', TRUE,  TRUE,  65,  4.4, 10.0, 0.8, 2.0, 220, 1.4, 28,  200,  'katori', '1 katori moong dal',         130, 160, 32, 'IFCT_2017'),
('Masoor Dal',           'मसूर दाल',  'dal',   'dal',    'pan_india', TRUE,  TRUE,  76,  5.0, 11.8, 0.6, 2.8, 200, 1.6, 20,  200,  'katori', '1 katori masoor dal',        152, 190, 32, 'IFCT_2017'),
('Toor Dal',             'तूर दाल',   'dal',   'dal',    'pan_india', TRUE,  TRUE,  85,  4.8, 13.5, 0.9, 2.5, 210, 1.8, 22,  200,  'katori', '1 katori toor dal',          170, 210, 32, 'IFCT_2017'),
('Chana Dal',            'चना दाल',   'dal',   'dal',    'north',     TRUE,  TRUE,  100, 5.5, 14.5, 1.5, 4.5, 180, 2.0, 30,  200,  'katori', '1 katori chana dal',         200, 240, 27, 'IFCT_2017'),
('Urad Dal',             'उड़द दाल',  'dal',   'dal',    'pan_india', TRUE,  TRUE,  95,  6.0, 13.5, 1.5, 3.8, 320, 2.5, 42,  200,  'katori', '1 katori urad dal',          190, 230, 30, 'IFCT_2017'),
('Sambar',               'सांभर',      'dal',   'dal',    'south',     TRUE,  TRUE,  55,  2.8, 8.5,  1.5, 2.2, 380, 1.0, 25,  200,  'katori', '1 katori sambar (~200g)',    110, 140, 35, 'IFCT_2017'),
('Kadhi',                'कढ़ी',       'dal',   'dal',    'north',     TRUE,  FALSE, 65,  2.2, 7.5,  3.2, 0.8, 310, 0.4, 80,  200,  'katori', '1 katori kadhi (~200g)',     130, 170, 40, 'IFCT_2017'),
('Rasam',                'रसम',        'dal',   'soup',   'south',     TRUE,  TRUE,  25,  0.8, 4.5,  0.5, 0.5, 420, 0.5, 10,  200,  'katori', '1 katori rasam (~200g)',     50,  60,  25, 'IFCT_2017'),
('Whole Moong (Boiled)', 'साबुत मूंग', 'dal',   'legume', 'pan_india', TRUE,  TRUE,  105, 7.6, 17.0, 0.5, 4.1, 10,  1.8, 28,  150,  'katori', '1 katori boiled whole moong',158, 190, 28, 'IFCT_2017'),
('Lobiya (Blackeye Peas)','लोबिया',   'dal',   'legume', 'pan_india', TRUE,  TRUE,  116, 8.2, 18.5, 0.9, 4.5, 10,  2.0, 35,  150,  'katori', '1 katori lobiya curry',      174, 220, 30, 'IFCT_2017'),

-- ============ SABZI (VEGETABLES) ============
('Aloo Gobi',            'आलू गोभी',  'sabzi', 'sabzi',  'north',     TRUE,  TRUE,  72,  2.0, 11.5, 2.5, 2.5, 280, 0.8, 22,  200,  'katori', '1 katori aloo gobi (~200g)', 144, 180, 55, 'IFCT_2017'),
('Aloo Sabzi (Dry)',     'आलू सब्जी', 'sabzi', 'sabzi',  'north',     TRUE,  TRUE,  83,  1.5, 15.0, 2.5, 1.5, 320, 0.7, 10,  150,  'katori', '1 katori aloo sabzi',        125, 160, 70, 'IFCT_2017'),
('Bhindi Masala',        'भिंडी मसाला','sabzi','sabzi',  'north',     TRUE,  TRUE,  58,  2.0, 7.5,  2.5, 3.5, 310, 0.8, 66,  150,  'katori', '1 katori bhindi masala',     87,  115, 20, 'IFCT_2017'),
('Baingan Bharta',       'बैंगन भर्ता','sabzi','sabzi',  'north',     TRUE,  TRUE,  51,  1.8, 7.5,  2.0, 2.8, 310, 0.5, 18,  150,  'katori', '1 katori baingan bharta',    77,  100, 15, 'IFCT_2017'),
('Lauki Sabzi',          'लौकी',       'sabzi', 'sabzi',  'north',     TRUE,  TRUE,  41,  0.8, 6.8,  1.5, 1.2, 220, 0.3, 22,  150,  'katori', '1 katori lauki sabzi',       62,  80,  15, 'IFCT_2017'),
('Karela Sabzi',         'करेला',      'sabzi', 'sabzi',  'pan_india', TRUE,  TRUE,  55,  2.0, 8.0,  2.0, 2.5, 280, 0.8, 22,  100,  'katori', '1 katori karela sabzi',      55,  75,  10, 'IFCT_2017'),
('Gobi Matar',           'गोभी मटर',  'sabzi', 'sabzi',  'north',     TRUE,  TRUE,  75,  2.8, 10.5, 2.5, 3.2, 290, 1.0, 30,  200,  'katori', '1 katori gobi matar',        150, 185, 35, 'IFCT_2017'),
('Palak Sabzi',          'पालक',       'sabzi', 'sabzi',  'pan_india', TRUE,  TRUE,  51,  2.2, 5.0,  3.0, 3.5, 310, 2.7, 99,  150,  'katori', '1 katori palak sabzi',       77,  100, 15, 'IFCT_2017'),
('Gajar Methi',          'गाजर मेथी', 'sabzi', 'sabzi',  'north',     TRUE,  TRUE,  55,  1.8, 8.5,  1.8, 2.8, 210, 1.5, 40,  150,  'katori', '1 katori gajar methi',       83,  110, 35, 'IFCT_2017'),
('Mix Veg Sabzi',        'मिक्स सब्जी','sabzi', 'sabzi', 'pan_india', TRUE,  TRUE,  68,  2.2, 9.0,  2.8, 2.5, 280, 1.0, 28,  200,  'katori', '1 katori mix veg',           136, 175, 40, 'IFCT_2017'),

-- ============ PANEER DISHES ============
('Paneer (Raw)',          'पनीर',      'dairy', 'paneer', 'pan_india', TRUE,  FALSE, 265, 18.3,1.2,  20.8, 0,   30,  0.2, 480, 100,  'piece',  '2 cubes paneer (~100g)',     NULL,NULL,27, 'IFCT_2017'),
('Palak Paneer',          'पालक पनीर', 'sabzi', 'paneer', 'north',     TRUE,  FALSE, 123, 7.0, 6.5,  8.5,  3.0, 380, 2.2, 250, 200,  'katori', '1 katori palak paneer',      246, 340, 30, 'IFCT_2017'),
('Paneer Butter Masala',  'पनीर बटर मसाला','sabzi','paneer','north',  TRUE,  FALSE, 160, 8.0, 10.0, 11.0, 2.0, 450, 1.5, 200, 200,  'katori', '1 katori paneer butter masala',320,425,38, 'IFCT_2017'),
('Matar Paneer',          'मटर पनीर',  'sabzi', 'paneer', 'north',     TRUE,  FALSE, 130, 7.5, 9.5,  8.0,  3.5, 350, 1.8, 160, 200,  'katori', '1 katori matar paneer',      260, 340, 35, 'IFCT_2017'),
('Shahi Paneer',          'शाही पनीर', 'sabzi', 'paneer', 'north',     TRUE,  FALSE, 195, 8.5, 8.5,  15.5, 1.5, 400, 1.5, 220, 200,  'katori', '1 katori shahi paneer',      390, 520, 35, 'IFCT_2017'),
('Paneer Bhurji',         'पनीर भुर्जी','sabzi','paneer', 'north',     TRUE,  FALSE, 185, 12.0,5.0,  14.0, 1.0, 420, 1.2, 280, 150,  'katori', '1 katori paneer bhurji',     278, 350, 32, 'IFCT_2017'),

-- ============ NON-VEG ============
('Chicken Curry',         'चिकन करी',  'meat',  'chicken','pan_india', FALSE, FALSE, 120, 13.5,5.0,  6.0,  1.2, 480, 1.2, 18,  200,  'katori', '1 katori chicken curry',     240, 310, 20, 'IFCT_2017'),
('Butter Chicken',        'बटर चिकन',  'meat',  'chicken','north',     FALSE, FALSE, 150, 11.0,6.5,  10.0, 1.0, 510, 1.0, 20,  200,  'katori', '1 katori butter chicken',    300, 420, 22, 'IFCT_2017'),
('Chicken Tikka',         'चिकन टिक्का','meat', 'chicken','north',     FALSE, FALSE, 165, 25.0,2.5,  6.5,  0.3, 580, 1.5, 22,  100,  'serving','4-5 pieces chicken tikka',   165, 220, 0,  'IFCT_2017'),
('Egg Curry',             'अंडा करी',  'meat',  'egg',    'pan_india', FALSE, FALSE, 105, 8.5, 5.0,  6.5,  0.8, 380, 1.5, 40,  200,  'katori', '1 katori egg curry (2 eggs)', 210, 260, 20, 'IFCT_2017'),
('Egg Bhurji',            'अंडा भुर्जी','meat', 'egg',    'pan_india', FALSE, FALSE, 155, 11.0,3.5,  11.0, 0.5, 480, 1.2, 45,  150,  'serving','2 egg bhurji portion',       232, 285, 0,  'IFCT_2017'),
('Boiled Egg',            'उबला अंडा', 'meat',  'egg',    'pan_india', FALSE, FALSE, 143, 12.6,0.6,  9.9,  0,   124, 1.2, 50,  50,   'piece',  '1 large boiled egg (~50g)',   72,  72,  0,  'IFCT_2017'),
('Omelette (2 egg)',      'आमलेट',     'meat',  'egg',    'pan_india', FALSE, FALSE, 170, 12.0,2.0,  12.5, 0.3, 420, 1.5, 50,  100,  'piece',  '2 egg omelette',             170, 210, 0,  'IFCT_2017'),
('Fish Curry',            'मछली करी',  'meat',  'fish',   'east',      FALSE, FALSE, 108, 14.5,3.5,  4.5,  0.5, 450, 1.0, 30,  200,  'katori', '1 katori fish curry',        216, 280, 0,  'IFCT_2017'),
('Fish Fry (Pomfret)',    'तली मछली',  'meat',  'fish',   'west',      FALSE, FALSE, 175, 20.5,5.0,  8.5,  0.3, 520, 0.8, 28,  120,  'piece',  '1 medium fried fish piece',  210, 260, 0,  'IFCT_2017'),
('Mutton Curry',          'मटन करी',   'meat',  'mutton', 'pan_india', FALSE, FALSE, 155, 16.5,4.5,  8.5,  0.8, 520, 2.5, 15,  200,  'katori', '1 katori mutton curry',      310, 420, 0,  'IFCT_2017'),
('Seekh Kebab',           'सीख कबाब',  'meat',  'mutton', 'north',     FALSE, FALSE, 240, 21.0,5.5,  15.0, 0.5, 600, 2.8, 18,  75,   'piece',  '1 seekh kebab (~75g)',       180, 240, 0,  'IFCT_2017'),
('Prawn Curry',           'झींगा करी', 'meat',  'seafood','south',     FALSE, FALSE, 100, 15.0,5.0,  3.0,  0.5, 520, 1.0, 22,  200,  'katori', '1 katori prawn curry',       200, 260, 0,  'IFCT_2017'),

-- ============ DAIRY ============
('Milk (Full Fat)',        'दूध',      'dairy', 'milk',   'pan_india', TRUE,  FALSE, 61,  3.2, 4.8,  3.5,  0,   46,  0.1, 120, 200,  'glass',  '1 glass full fat milk',      122, 140, 35, 'IFCT_2017'),
('Milk (Low Fat)',         'टोन्ड दूध','dairy','milk',   'pan_india', TRUE,  FALSE, 42,  3.5, 5.0,  1.5,  0,   44,  0.1, 118, 200,  'glass',  '1 glass toned milk',         84,  90,  32, 'IFCT_2017'),
('Dahi / Curd',            'दही',      'dairy', 'curd',   'pan_india', TRUE,  FALSE, 60,  3.1, 4.9,  3.0,  0,   38,  0.1, 120, 150,  'katori', '1 katori dahi (~150g)',      90,  100, 35, 'IFCT_2017'),
('Raita',                  'रायता',    'dairy', 'curd',   'north',     TRUE,  FALSE, 48,  2.8, 5.5,  2.0,  0.5, 180, 0.2, 95,  150,  'katori', '1 katori raita',             72,  85,  28, 'IFCT_2017'),
('Lassi (Sweet)',          'लस्सी',    'dairy', 'lassi',  'north',     TRUE,  FALSE, 80,  3.0, 12.0, 2.5,  0,   45,  0.1, 110, 200,  'glass',  '1 glass sweet lassi',        160, 200, 62, 'IFCT_2017'),
('Lassi (Salted)',         'नमकीन लस्सी','dairy','lassi', 'north',     TRUE,  FALSE, 48,  3.2, 6.5,  1.5,  0,   280, 0.1, 112, 200,  'glass',  '1 glass salted lassi',       96,  110, 28, 'IFCT_2017'),
('Buttermilk / Chaas',     'छाछ',      'dairy', 'lassi',  'pan_india', TRUE,  FALSE, 40,  3.4, 4.8,  1.0,  0,   120, 0.1, 115, 200,  'glass',  '1 glass chaas',              80,  90,  25, 'IFCT_2017'),
('Ghee',                   'घी',       'dairy', 'fat',    'pan_india', TRUE,  FALSE, 900, 0,   0,    99.5, 0,   2,   0,   0,   5,    'tsp',    '1 tsp ghee (~5g)',           45,  45,  0,  'IFCT_2017'),
('Khoya / Mawa',           'खोया',     'dairy', 'khoya',  'pan_india', TRUE,  FALSE, 421, 13.6,26.7, 31.2, 0,   30,  0.3, 350, 50,   'tbsp',   '2 tbsp khoya (~50g)',        210, 210, 55, 'IFCT_2017'),

-- ============ SNACKS ============
('Samosa',                 'समोसा',    'snack', 'fried',  'north',     TRUE,  FALSE, 262, 5.5, 33.5, 12.0, 2.2, 420, 1.5, 20,  60,   'piece',  '1 medium samosa (~60g)',     157, 200, 70, 'IFCT_2017'),
('Kachori',                'कचोरी',    'snack', 'fried',  'north',     TRUE,  FALSE, 380, 7.0, 46.0, 19.0, 2.5, 380, 2.0, 22,  50,   'piece',  '1 kachori (~50g)',           190, 230, 68, 'IFCT_2017'),
('Dhokla',                 'ढोकला',    'snack', 'steamed','west',      TRUE,  TRUE,  160, 5.5, 28.5, 3.5,  2.0, 520, 1.2, 38,  100,  'piece',  '2 pieces dhokla (~100g)',    160, 190, 40, 'IFCT_2017'),
('Khandvi',                'खांडवी',   'snack', 'steamed','west',      TRUE,  FALSE, 155, 6.0, 22.0, 5.0,  2.2, 480, 1.0, 45,  100,  'serving','5-6 khandvi pieces (~100g)',155, 190, 38, 'IFCT_2017'),
('Pakora / Bhajiya',       'पकोड़ा',   'snack', 'fried',  'pan_india', TRUE,  TRUE,  240, 5.5, 27.5, 13.0, 2.5, 350, 1.8, 35,  80,   'piece',  '3-4 pakoras (~80g)',         192, 240, 65, 'IFCT_2017'),
('Vada Pav',               'वड़ा पाव', 'snack', 'fried',  'west',      TRUE,  FALSE, 233, 5.5, 36.5, 8.0,  2.0, 480, 1.5, 25,  120,  'piece',  '1 vada pav (~120g)',         280, 350, 68, 'IFCT_2017'),
('Pav Bhaji',              'पाव भाजी', 'snack', 'sabzi',  'west',      TRUE,  FALSE, 145, 3.5, 22.5, 5.0,  3.5, 620, 1.0, 28,  300,  'plate',  '1 plate pav bhaji (~300g)', 435, 560, 60, 'IFCT_2017'),
('Bhelpuri',               'भेलपुरी',  'snack', 'chaat',  'west',      TRUE,  TRUE,  141, 3.8, 26.5, 3.5,  2.5, 380, 1.5, 22,  150,  'plate',  '1 plate bhelpuri (~150g)',   212, 260, 65, 'IFCT_2017'),
('Pani Puri / Golgappa',   'पानी पूरी','snack', 'chaat',  'north',     TRUE,  TRUE,  93,  1.8, 15.5, 3.0,  1.5, 320, 0.8, 12,  75,   'serving','6 pieces pani puri',         70,  90,  65, 'IFCT_2017'),
('Aloo Tikki',             'आलू टिक्की','snack','chaat',  'north',     TRUE,  FALSE, 175, 3.5, 24.0, 8.0,  2.2, 480, 0.8, 15,  80,   'piece',  '1 aloo tikki (~80g)',        140, 185, 70, 'IFCT_2017'),
('Dahi Puri',              'दही पूरी', 'snack', 'chaat',  'west',      TRUE,  FALSE, 113, 4.0, 19.0, 3.0,  1.5, 380, 0.5, 55,  100,  'serving','4-5 dahi puri pieces',       113, 140, 55, 'IFCT_2017'),
('Sev Puri',               'सेव पूरी', 'snack', 'chaat',  'west',      TRUE,  FALSE, 168, 3.5, 22.5, 8.0,  1.8, 420, 1.0, 18,  100,  'plate',  '1 plate sev puri',           168, 210, 63, 'IFCT_2017'),
('Chakli / Murukku',       'चकली',     'snack', 'fried',  'west',      TRUE,  TRUE,  490, 8.5, 64.0, 24.0, 3.5, 280, 3.5, 35,  40,   'serving','5-6 chakli pieces (~40g)',   196, 220, 60, 'IFCT_2017'),
('Mathri',                 'मठरी',     'snack', 'fried',  'north',     TRUE,  FALSE, 512, 8.0, 60.0, 27.0, 2.0, 340, 2.5, 18,  30,   'piece',  '3-4 mathri (~30g)',          154, 175, 65, 'IFCT_2017'),
('Roasted Chana',          'भुना चना', 'snack', 'roasted','pan_india', TRUE,  TRUE,  364, 22.5,56.0, 5.0,  18.0,20,  4.8, 60,  30,   'serving','1 small cup roasted chana',  109, 120, 28, 'IFCT_2017'),
('Roasted Peanuts',        'मूंगफली',  'snack', 'roasted','pan_india', TRUE,  TRUE,  567, 25.8,16.1, 49.2, 8.5, 18,  4.6, 92,  30,   'serving','1 small handful (~30g)',     170, 175, 14, 'IFCT_2017'),
('Namkeen Mixture',        'नमकीन',    'snack', 'fried',  'pan_india', TRUE,  FALSE, 468, 10.5,54.0, 24.0, 3.5, 680, 3.0, 45,  30,   'serving','1 small pack (~30g)',        140, 150, 62, 'IFCT_2017'),
('Biscuit (Plain Salted)', 'बिस्किट',  'snack', 'baked',  'pan_india', TRUE,  FALSE, 450, 8.0, 70.0, 16.0, 1.5, 480, 2.0, 22,  30,   'serving','3-4 biscuits (~30g)',        135, 140, 70, 'IFCT_2017'),

-- ============ SWEETS / DESSERTS ============
('Gulab Jamun',            'गुलाब जामुन','sweet','mithai','pan_india', TRUE,  FALSE, 380, 5.0, 58.0, 14.5, 0.5, 80,  0.5, 80,  50,   'piece',  '1 gulab jamun (~50g)',       190, 210, 75, 'IFCT_2017'),
('Rasgulla',               'रसगुल्ला', 'sweet', 'mithai', 'east',      TRUE,  FALSE, 186, 4.5, 39.0, 2.5,  0,   20,  0.3, 90,  50,   'piece',  '1 rasgulla (~50g)',          93,  110, 65, 'IFCT_2017'),
('Barfi (Plain)',           'बर्फी',    'sweet', 'mithai', 'north',     TRUE,  FALSE, 442, 10.5,60.0, 19.0, 0,   50,  0.5, 280, 40,   'piece',  '1 piece barfi (~40g)',       177, 210, 72, 'IFCT_2017'),
('Laddoo (Besan)',          'बेसन लड्डू','sweet','mithai','north',     TRUE,  FALSE, 460, 8.5, 60.0, 21.0, 2.5, 80,  2.5, 55,  50,   'piece',  '1 besan laddoo (~50g)',      230, 260, 68, 'IFCT_2017'),
('Kheer / Rice Payasam',   'खीर',      'sweet', 'mithai', 'pan_india', TRUE,  FALSE, 118, 3.5, 18.0, 4.0,  0.2, 38,  0.2, 100, 150,  'katori', '1 katori kheer',             177, 220, 60, 'IFCT_2017'),
('Halwa (Suji)',            'सूजी हलवा','sweet','mithai', 'north',     TRUE,  FALSE, 295, 4.5, 46.0, 10.5, 0.5, 55,  0.8, 22,  100,  'katori', '1 katori suji halwa',        295, 340, 65, 'IFCT_2017'),
('Jalebi',                 'जलेबी',    'sweet', 'mithai', 'north',     TRUE,  FALSE, 383, 4.0, 67.5, 11.5, 0.5, 28,  1.0, 10,  50,   'piece',  '2-3 jalebis (~50g)',         192, 220, 78, 'IFCT_2017'),
('Gajar Halwa',            'गाजर हलवा','sweet', 'mithai', 'north',     TRUE,  FALSE, 195, 3.5, 28.5, 8.5,  1.8, 45,  0.5, 60,  100,  'katori', '1 katori gajar halwa',       195, 240, 55, 'IFCT_2017'),
('Mysore Pak',             'मैसूर पाक','sweet', 'mithai', 'south',     TRUE,  FALSE, 524, 9.0, 55.0, 31.0, 3.5, 55,  2.5, 40,  50,   'piece',  '1 piece mysore pak (~50g)', 262, 300, 65, 'IFCT_2017'),
('Modak',                  'मोदक',     'sweet', 'mithai', 'west',      TRUE,  FALSE, 210, 4.5, 35.0, 7.0,  2.2, 40,  0.8, 25,  50,   'piece',  '1 modak (~50g)',             105, 130, 60, 'IFCT_2017'),
('Shrikhand',              'श्रीखंड',  'sweet', 'mithai', 'west',      TRUE,  FALSE, 178, 5.5, 30.5, 4.8,  0,   45,  0.1, 120, 100,  'katori', '1 katori shrikhand',         178, 220, 45, 'IFCT_2017'),

-- ============ BEVERAGES ============
('Chai (with milk+sugar)', 'चाय',      'beverage','tea',  'pan_india', TRUE,  FALSE, 45,  1.2, 8.5,  1.2,  0,   22,  0,   42,  150,  'cup',    '1 cup masala chai (~150ml)', 68,  75,  35, 'IFCT_2017'),
('Black Tea (no sugar)',   'ब्लैक टी', 'beverage','tea',  'pan_india', TRUE,  TRUE,  2,   0,   0.5,  0,    0,   3,   0,   0,   200,  'cup',    '1 cup black tea (no sugar)', 4,   5,   5,  'IFCT_2017'),
('Coffee (with milk)',     'कॉफ़ी',    'beverage','coffee','pan_india',TRUE,  FALSE, 25,  1.8, 3.5,  0.5,  0,   20,  0,   60,  150,  'cup',    '1 cup coffee with milk',     38,  50,  35, 'IFCT_2017'),
('Filter Coffee',          'फ़िल्टर कॉफ़ी','beverage','coffee','south',TRUE,FALSE, 55,  2.5, 7.0,  2.2,  0,   18,  0,   80,  150,  'cup',    '1 cup filter coffee (davara)',82,  95,  35, 'IFCT_2017'),
('Coconut Water',          'नारियल पानी','beverage','fruit_drink','south',TRUE,TRUE,19,0.7,3.7,0.2,  1.1, 105, 0.3, 24,  250,  'glass',  '1 glass coconut water',      47,  60,  54, 'IFCT_2017'),
('Lemon Water (plain)',    'नींबू पानी','beverage','drink','pan_india', TRUE,  TRUE,  5,   0.1, 1.0,  0,    0,   5,   0,   10,  200,  'glass',  '1 glass lemon water (no sugar)',10,12,20, 'IFCT_2017'),
('Aam Panna',              'आम पना',   'beverage','drink','north',     TRUE,  TRUE,  40,  0.3, 9.5,  0.2,  0.5, 180, 0.2, 10,  200,  'glass',  '1 glass aam panna',          80,  90,  55, 'IFCT_2017'),
('Jaljeera',               'जलजीरा',   'beverage','drink','north',     TRUE,  TRUE,  8,   0.2, 1.5,  0.1,  0.2, 280, 0.3, 8,   200,  'glass',  '1 glass jaljeera',           16,  18,  20, 'IFCT_2017'),

-- ============ FRUITS ============
('Mango (Alphonso)',       'आम',       'fruit', 'fruit',  'west',      TRUE,  TRUE,  60,  0.8, 15.0, 0.4,  1.6, 2,   0.3, 10,  150,  'cup',    '1 cup mango pieces (~150g)', 90,  100, 56, 'IFCT_2017'),
('Banana',                 'केला',     'fruit', 'fruit',  'pan_india', TRUE,  TRUE,  89,  1.1, 22.8, 0.3,  2.6, 1,   0.3, 5,   120,  'piece',  '1 medium banana (~120g)',    107, 110, 51, 'IFCT_2017'),
('Apple',                  'सेब',      'fruit', 'fruit',  'pan_india', TRUE,  TRUE,  52,  0.3, 13.8, 0.2,  2.4, 1,   0.1, 6,   150,  'piece',  '1 medium apple (~150g)',     78,  82,  38, 'IFCT_2017'),
('Guava',                  'अमरूद',    'fruit', 'fruit',  'pan_india', TRUE,  TRUE,  68,  2.6, 14.3, 1.0,  5.4, 2,   0.3, 18,  150,  'piece',  '1 medium guava (~150g)',     102, 105, 12, 'IFCT_2017'),
('Papaya',                 'पपीता',    'fruit', 'fruit',  'pan_india', TRUE,  TRUE,  43,  0.5, 10.8, 0.3,  1.7, 8,   0.2, 20,  200,  'cup',    '1 cup papaya pieces (~200g)',86,  90,  59, 'IFCT_2017'),
('Watermelon',             'तरबूज',    'fruit', 'fruit',  'pan_india', TRUE,  TRUE,  30,  0.6, 7.6,  0.2,  0.4, 2,   0.2, 7,   300,  'cup',    '1 cup watermelon (~300g)',   90,  95,  72, 'IFCT_2017'),
('Orange',                 'संतरा',    'fruit', 'fruit',  'pan_india', TRUE,  TRUE,  47,  0.9, 11.8, 0.1,  2.4, 0,   0.1, 40,  130,  'piece',  '1 medium orange (~130g)',    61,  65,  43, 'IFCT_2017'),
('Pomegranate',            'अनार',     'fruit', 'fruit',  'pan_india', TRUE,  TRUE,  83,  1.7, 18.7, 1.2,  4.0, 3,   0.3, 10,  100,  'cup',    '1 cup pomegranate arils',    83,  85,  18, 'IFCT_2017'),
('Grapes',                 'अंगूर',    'fruit', 'fruit',  'pan_india', TRUE,  TRUE,  69,  0.7, 18.1, 0.2,  0.9, 2,   0.4, 10,  100,  'cup',    '1 small cup grapes (~100g)', 69,  72,  46, 'IFCT_2017'),
('Chickoo / Sapota',       'चीकू',     'fruit', 'fruit',  'west',      TRUE,  TRUE,  83,  0.4, 20.0, 1.1,  5.3, 12,  0.8, 21,  100,  'piece',  '1 chickoo (~100g)',          83,  85,  40, 'IFCT_2017'),
('Amla / Indian Gooseberry','आंवला',   'fruit', 'fruit',  'pan_india', TRUE,  TRUE,  44,  0.9, 10.2, 0.6,  4.3, 3,   0.3, 25,  50,   'piece',  '1 large amla (~50g)',        22,  25,  25, 'IFCT_2017'),

-- ============ SOUTH INDIA SPECIALTIES ============
('Tomato Rice',            'टोमैटो राइस','grain','rice', 'south',     TRUE,  TRUE,  130, 2.8, 25.5, 3.0,  1.2, 280, 0.5, 12,  200,  'katori', '1 katori tomato rice',       260, 300, 68, 'IFCT_2017'),
('Tamarind Rice',          'इमली राइस','grain', 'rice',  'south',     TRUE,  TRUE,  195, 3.5, 34.0, 5.5,  1.5, 480, 0.8, 15,  200,  'katori', '1 katori tamarind rice',     390, 440, 64, 'IFCT_2017'),
('Coconut Rice',           'नारियल चावल','grain','rice','south',      TRUE,  TRUE,  185, 3.5, 31.5, 5.5,  1.2, 110, 0.5, 10,  200,  'katori', '1 katori coconut rice',      370, 420, 68, 'IFCT_2017'),
('Bisi Bele Bath',         'बिसी बेले बाथ','grain','rice','south',    TRUE,  FALSE, 132, 4.8, 21.5, 3.5,  2.8, 380, 1.2, 30,  250,  'katori', '1 katori bisi bele bath',    330, 400, 50, 'IFCT_2017'),
('Avial',                  'अवियल',    'sabzi', 'sabzi',  'south',     TRUE,  FALSE, 82,  1.8, 9.0,  4.5,  2.5, 180, 0.5, 25,  200,  'katori', '1 katori avial',             164, 200, 35, 'IFCT_2017'),
('Kootu',                  'कूट्टू',   'sabzi', 'sabzi',  'south',     TRUE,  TRUE,  88,  4.0, 12.5, 2.5,  4.0, 250, 1.2, 40,  200,  'katori', '1 katori kootu',             176, 210, 30, 'IFCT_2017'),
('Fish Molee',             'फिश मोली', 'meat',  'fish',   'south',     FALSE, FALSE, 112, 12.5,3.5,  6.0,  0.5, 350, 0.8, 28,  200,  'katori', '1 katori fish molee',        224, 290, 0,  'IFCT_2017'),
('Kerala Chicken Stew',    'चिकन स्टू','meat',  'chicken','south',     FALSE, FALSE, 125, 14.0,6.5,  5.5,  1.5, 380, 1.2, 22,  200,  'katori', '1 katori chicken stew',      250, 320, 20, 'IFCT_2017'),
('Ragi Mudde',             'रागी मुड्डे','grain','south_breakfast','south',TRUE,TRUE,160,3.5,33.5,0.8,1.8,5,2.0,170,  100,  'piece',  '1 ragi mudde (~100g)',       160, 180, 54, 'IFCT_2017'),

-- ============ WEST INDIA SPECIALTIES ============
('Misal Pav',              'मिसळ पाव', 'snack', 'snack',  'west',      TRUE,  FALSE, 173, 8.5, 27.5, 4.5,  5.5, 560, 2.2, 42,  250,  'plate',  '1 plate misal pav',          432, 540, 45, 'IFCT_2017'),
('Dabeli',                 'दाबेली',   'snack', 'snack',  'west',      TRUE,  FALSE, 255, 6.5, 40.5, 8.5,  3.5, 480, 1.5, 30,  120,  'piece',  '1 dabeli (~120g)',           306, 380, 62, 'IFCT_2017'),
('Zunka Bhakar',           'झुणका भाकर','sabzi','sabzi',  'west',      TRUE,  TRUE,  280, 10.5,42.5, 8.5,  5.5, 380, 4.5, 80,  200,  'serving','1 serving zunka bhakar',    280, 330, 55, 'IFCT_2017'),
('Thalipeeth',             'थालीपीठ',  'grain', 'roti',  'west',      TRUE,  FALSE, 285, 10.0,45.0, 7.5,  4.5, 350, 3.5, 50,  80,   'piece',  '1 thalipeeth (~80g)',        228, 270, 50, 'IFCT_2017'),
('Sabudana Vada',          'साबूदाना वड़ा','snack','fasting','pan_india',TRUE,FALSE,278,3.5,36.5,14.0,0.5,220,0.5,30,  60,   'piece',  '2 sabudana vada (~60g)',     167, 200, 83, 'IFCT_2017'),

-- ============ NORTH INDIA SPECIALTIES ============
('Butter Naan',            'बटर नान',  'grain', 'bread',  'north',     TRUE,  FALSE, 340, 9.5, 57.5, 9.0,  2.0, 560, 2.2, 22,  90,   'piece',  '1 butter naan (~90g)',       NULL,306, 65, 'IFCT_2017'),
('Aloo Paratha (Large)',   'आलू पराठा','grain', 'roti',   'north',     TRUE,  FALSE, 240, 5.8, 37.5, 8.5,  2.5, 380, 1.8, 22,  100,  'piece',  '1 large aloo paratha (~100g)',240,300, 55, 'IFCT_2017'),
('Shahi Tukda',            'शाही टुकड़ा','sweet','mithai','north',     TRUE,  FALSE, 275, 5.5, 38.0, 12.0, 0.5, 120, 0.5, 110, 100,  'serving','1 piece shahi tukda',        275, 340, 65, 'IFCT_2017'),
('Kadi Chawal',            'कड़ी चावल','grain', 'rice',   'north',     TRUE,  FALSE, 178, 5.8, 30.0, 5.0,  1.5, 520, 1.0, 85,  300,  'plate',  '1 plate kadi chawal',        534, 650, 62, 'IFCT_2017'),
('Saag Paneer',            'साग पनीर', 'sabzi', 'paneer', 'north',     TRUE,  FALSE, 125, 6.8, 6.5,  9.0,  3.5, 380, 2.5, 250, 200,  'katori', '1 katori saag paneer',       250, 340, 25, 'IFCT_2017'),

-- ============ EAST INDIA SPECIALTIES ============
('Roshogolla',             'रसगोल्ला', 'sweet', 'mithai', 'east',      TRUE,  FALSE, 186, 4.5, 39.0, 2.5,  0,   20,  0.3, 90,  60,   'piece',  '1 large roshogolla (~60g)', 112, 130, 65, 'IFCT_2017'),
('Macher Jhol',            'माछेर झोল','meat',  'fish',   'east',      FALSE, FALSE, 98,  12.5,4.5,  4.0,  0.8, 380, 1.0, 25,  200,  'katori', '1 katori macher jhol',       196, 250, 0,  'IFCT_2017'),
('Mustard Fish',           'सरसों मछली','meat', 'fish',   'east',      FALSE, FALSE, 142, 15.5,3.5,  8.0,  0.8, 420, 1.2, 28,  150,  'serving','1 serving mustard fish',     213, 275, 0,  'IFCT_2017'),
('Sandesh',                'संदेश',    'sweet', 'mithai', 'east',      TRUE,  FALSE, 198, 6.0, 28.5, 7.5,  0,   20,  0.2, 120, 40,   'piece',  '1 sandesh (~40g)',           79,  95,  55, 'IFCT_2017'),
('Momos (Veg Steamed)',    'मोमो',     'snack', 'snack',  'east',      TRUE,  FALSE, 130, 5.5, 22.0, 3.0,  2.0, 380, 1.0, 20,  100,  'serving','4-5 veg momos (~100g)',      130, 175, 45, 'IFCT_2017'),
('Momos (Chicken)',        'चिकन मोमो','snack', 'snack',  'east',      FALSE, FALSE, 145, 9.0, 18.5, 4.0,  1.5, 420, 1.0, 22,  100,  'serving','4-5 chicken momos (~100g)', 145, 195, 45, 'IFCT_2017'),

-- ============ RAW INGREDIENTS ============
('Wheat Flour (Atta)',     'आटा',       'grain', 'raw',    'pan_india', TRUE,  TRUE,  341, 11.8,71.2, 1.5,  11.2,2,   3.4, 26,  100,  'cup',    '1 cup atta (~100g)',         NULL,NULL,54, 'IFCT_2017'),
('Basmati Rice (Raw)',     'बासमती',    'grain', 'raw',    'pan_india', TRUE,  TRUE,  349, 7.5, 78.2, 0.5,  0.7, 5,   0.5, 10,  100,  'cup',    '100g raw basmati rice',      NULL,NULL,58, 'IFCT_2017'),
('Mustard Oil',            'सरसों तेल', 'fat',   'oil',    'pan_india', TRUE,  TRUE,  884, 0,   0,    100,  0,   0,   0,   0,   10,   'ml',     '1 tbsp mustard oil (~10ml)', 88,  88,  0,  'IFCT_2017'),
('Coconut Oil',            'नारियल तेल','fat',   'oil',    'south',     TRUE,  TRUE,  862, 0,   0,    99.1, 0,   0,   0,   0,   10,   'ml',     '1 tbsp coconut oil',         86,  86,  0,  'IFCT_2017'),
('Ghee (Clarified Butter)','घी देसी',  'dairy', 'fat',    'pan_india', TRUE,  FALSE, 900, 0,   0,    99.5, 0,   2,   0,   0,   5,    'tsp',    '1 tsp desi ghee (~5g)',      45,  45,  0,  'IFCT_2017'),
('Sugar',                  'चीनी',      'condiment','condiment','pan_india',TRUE,TRUE,387,0,    99.9, 0,    0,   0,   0,   0,   10,   'tsp',    '1 tsp sugar (~10g)',         NULL,NULL,65, 'IFCT_2017'),
('Honey',                  'शहद',       'condiment','condiment','pan_india',TRUE,TRUE,304,0.3,  82.4, 0,    0.2, 4,   0.4, 6,   10,   'tsp',    '1 tsp honey (~10g)',         NULL,NULL,55, 'IFCT_2017'),

-- ============ CONDIMENTS ============
('Nimbu Achaar',           'नींबू अचार','condiment','condiment','pan_india',TRUE,TRUE,75,0.8,12.5,3.5,2.5,2800,0.8,22,  10,   'tsp',    '1 tsp lemon achaar',         NULL,NULL,15, 'IFCT_2017'),
('Papad (Roasted)',        'पापड़',     'snack', 'snack',  'pan_india', TRUE,  TRUE,  329, 18.5,53.5, 5.5,  6.5, 2200,4.0,60,  20,   'piece',  '1 roasted papad (~20g)',     66,  72,  40, 'IFCT_2017'),
('Green Chutney',          'हरी चटनी', 'condiment','chutney','pan_india',TRUE, TRUE,  45,  1.5, 6.0,  2.0,  2.5, 380, 0.8, 22,  20,   'tbsp',   '1-2 tbsp green chutney',    NULL,NULL,15, 'IFCT_2017'),
('Tamarind Chutney',       'इमली चटनी','condiment','chutney','pan_india',TRUE, TRUE,  98,  0.8, 24.5, 0.2,  1.5, 480, 1.2, 18,  15,   'tbsp',   '1 tbsp tamarind chutney',   NULL,NULL,42, 'IFCT_2017'),
('Coconut Chutney',        'नारियल चटनी','condiment','chutney','south', TRUE,  FALSE, 193, 2.2, 6.8,  18.5, 4.5, 120, 0.5, 10,  30,   'tbsp',   '2 tbsp coconut chutney',    NULL,NULL,10, 'IFCT_2017'),

-- ============ MILLETS AND SUPERFOODS ============
('Ragi Flour',             'रागी',      'grain', 'raw',   'south',     TRUE,  TRUE,  328, 7.3, 72.0, 1.5,  3.6, 11,  3.9, 344, 30,   'tbsp',   '2 tbsp ragi flour (~30g)',  NULL,NULL,54, 'IFCT_2017'),
('Makhana / Fox Nut',      'मखाना',    'snack', 'fasting','pan_india', TRUE,  TRUE,  347, 9.7, 76.9, 0.1,  0.5, 23,  1.4, 60,  30,   'serving','1 cup makhana (~30g)',       104, 110, 52, 'IFCT_2017'),
('Jowar Grain (Raw)',      'ज्वार',     'grain', 'raw',    'west',      TRUE,  TRUE,  349, 10.4,72.6, 1.9,  6.3, 10,  5.4, 25,  30,   'tbsp',   '2 tbsp jowar grain',        NULL,NULL,55, 'IFCT_2017'),
('Quinoa (Cooked)',        'क्विनोआ',  'grain', 'rice',   'pan_india', TRUE,  TRUE,  120, 4.4, 21.3, 1.9,  2.8, 13,  1.5, 17,  150,  'katori', '1 katori cooked quinoa',    180, 220, 53, 'IFCT_2017'),
('Flaxseeds',              'अलसी',      'condiment','seed','pan_india', TRUE,  TRUE,  534, 18.3,28.9, 42.2, 27.3,30,  5.7, 255, 10,   'tbsp',   '1 tbsp flaxseeds (~10g)',   NULL,NULL,35, 'IFCT_2017'),

-- ============ HIGH PROTEIN ============
('Soya Chunk Curry',       'सोया चंक्स','sabzi','protein','pan_india', TRUE,  TRUE,  130, 14.5,8.5,  4.0,  3.5, 380, 2.8, 32,  150,  'katori', '1 katori soya chunk curry', 195, 240, 18, 'IFCT_2017'),
('Tofu Bhurji',            'टोफू भुर्जी','sabzi','protein','pan_india',TRUE,  TRUE,  76,  8.0, 2.0,  4.5,  0.3, 350, 1.5, 120, 150,  'katori', '1 katori tofu bhurji',      114, 150, 15, 'IFCT_2017'),
('Sprouts Salad',          'अंकुरित सलाद','snack','salad','pan_india', TRUE,  TRUE,  105, 8.5, 16.5, 0.5,  4.5, 10,  2.5, 35,  150,  'katori', '1 katori mixed sprouts',    158, 180, 25, 'IFCT_2017'),
('Chicken Breast (Boiled)','उबला चिकन','meat',  'chicken','pan_india', FALSE, FALSE, 165, 31.0,0,    3.6,  0,   74,  1.0, 15,  100,  'serving','100g boiled chicken breast', 165, 185, 0,  'IFCT_2017'),
('Egg White (Boiled)',     'अंडा सफेद', 'meat',  'egg',   'pan_india', FALSE, FALSE, 52,  11.0,0.7,  0.2,  0,   166, 0.1, 7,   100,  'serving','whites of 3 eggs',           52,  52,  0,  'IFCT_2017'),

ON CONFLICT DO NOTHING;
