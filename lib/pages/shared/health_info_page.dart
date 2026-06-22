import 'package:flutter/material.dart';

// ============ 颜色常量 ============
class _HColors {
  static const warmBg = Color(0xFFFFF9F0);
  static const warmBg2 = Color(0xFFFFF5E6);
  static const brick = Color(0xFFC45A1A);
  static const textPrimary = Color(0xFF000000);
  static const textSecondary = Color(0xFF333333);
  static const textTertiary = Color(0xFF666666);
  static const divider = Color(0xFFE5E5E5);
  static const dividerLight = Color(0xFFF0E6D6);
  static const cardBg = Color(0xFFFFFFFF);
  static const warmGray = Color(0xFFF5EDE0);
  static const tagBg = Color(0xFFFFF0E0);
}

// ============ 分类 ============
const _categories = ['全部', '高血压', '糖尿病', '心脏病', '养生', '饮食', '运动', '用药'];

// ============ 模拟文章数据 ============
class _Article {
  final int id;
  final String title;
  final String summary;
  final String category;
  final List<String> tags;
  final String time;
  final int views;
  final bool isRead;
  final bool isHot;
  final String imageAsset;
  final String content;

  const _Article({
    required this.id,
    required this.title,
    required this.summary,
    required this.category,
    required this.tags,
    required this.time,
    required this.views,
    this.isRead = false,
    this.isHot = false,
    required this.imageAsset,
    this.content = '',
  });
}

// ============ 推荐文章 ============
const _featuredArticles = [
  _Article(
    id: 1,
    title: '春季养生指南：老年人如何科学调理身体，预防季节性疾病',
    summary: '春季气温变化大，老年人免疫力相对较低，容易受到流感等疾病的侵袭。本文将从饮食、运动、作息三个方面...',
    category: '养生',
    tags: ['养生', '饮食'],
    time: '2小时前',
    views: 2358,
    imageAsset: 'assets/images/1.jpg',
    content: '''春季是万物复苏的季节，但对于老年人来说，春季也是各种疾病高发的时期。气温变化大、空气湿度增加，容易导致老年人免疫力下降，引发呼吸道感染、心血管疾病等问题。因此，科学合理的春季养生尤为重要。

一、饮食调理：清淡为主，营养均衡

春季饮食应以清淡、温补为主。建议多食用新鲜蔬菜水果，如菠菜、芹菜、韭菜等绿叶蔬菜，以及草莓、樱桃等时令水果。这些食物富含维生素和矿物质，有助于增强免疫力。

同时，适量增加优质蛋白质的摄入，如鱼肉、鸡蛋、豆制品等。老年人消化功能较弱，应避免过于油腻、辛辣的食物，少食多餐，每餐七分饱即可。

春季还可以多喝一些养生茶，如枸杞菊花茶清肝明目，玫瑰花茶疏肝解郁，陈皮普洱茶健脾祛湿。但注意不要空腹饮茶，以免刺激肠胃。

二、适度运动：循序渐进，持之以恒

春季是户外运动的好时节。建议老年人选择太极拳、散步、慢跑等温和的运动方式。运动时间以早晨太阳出来后或傍晚为宜，每次30分钟左右，微微出汗即可。

需要注意的是，春季早晚温差较大，运动前要做好热身，运动后及时擦干汗水，避免着凉。患有心脑血管疾病的老人，运动强度要适中，避免剧烈运动。运动时最好有人陪伴，随身携带手机和常用药品。

三、作息规律：早睡早起，保证睡眠

春季应顺应自然规律，早睡早起。建议晚上10点前入睡，早晨6-7点起床，保证每天7-8小时的睡眠时间。中午可适当午休30分钟，有助于恢复精力。

良好的睡眠质量对老年人的健康至关重要。睡前可用温水泡脚，促进血液循环，帮助入睡。保持卧室通风、安静、温度适宜。如长期失眠，可在医生指导下使用助眠药物，切勿自行滥用。

四、情志调养：保持乐观，心情舒畅

春季肝气旺盛，老年人容易出现情绪波动。保持乐观开朗的心态，多与家人朋友交流，参加社区活动，有助于身心健康。

可以培养一些兴趣爱好，如书法、绘画、园艺等，既能陶冶情操，又能丰富晚年生活。遇到烦恼时，及时向家人倾诉，不要闷在心里。学会"知足常乐"，以平和的心态面对生活中的不如意。

五、疾病预防：定期体检，及时就医

春季是流感、肺炎等呼吸道疾病的高发期，老年人应及时接种流感疫苗。同时，高血压、糖尿病等慢性病患者要按时服药，定期监测血压、血糖。

建议每半年进行一次全面体检，及时发现潜在健康问题。如出现持续咳嗽、胸闷、头晕等症状，应及时就医，切勿拖延。家中可常备体温计、血压计等基础医疗设备，方便日常监测。

春季养生重在"顺应自然"，只有饮食、运动、作息、情志四管齐下，才能真正做到防病于未然，享受健康愉快的晚年生活。''',
  ),
  _Article(
    id: 2,
    title: '地中海饮食：为什么它被称为"最长寿的饮食方式"',
    summary: '地中海饮食连续多年被评为全球最健康饮食模式，特别适合中老年人群。研究表明，坚持地中海饮食可...',
    category: '饮食',
    tags: ['饮食'],
    time: '昨天',
    views: 1892,
    isRead: true,
    imageAsset: 'assets/images/2.jpg',
    content: '''地中海饮食源自地中海沿岸国家（如希腊、意大利、西班牙）的传统饮食习惯，连续多年被《美国新闻与世界报道》评为全球最健康饮食模式第一名。

一、地中海饮食的核心原则

1. 以植物性食物为主：每天摄入大量蔬菜、水果、全谷物、豆类和坚果。
2. 橄榄油为主要脂肪来源：用特级初榨橄榄油替代黄油、猪油等饱和脂肪。
3. 适量摄入鱼类和海鲜：每周至少吃2-3次鱼，尤其是富含Omega-3脂肪酸的深海鱼。
4. 限制红肉摄入：红肉每月只吃几次，优先选择禽肉和豆制品作为蛋白质来源。

二、地中海饮食的健康益处

1. 保护心血管：橄榄油和鱼类中的不饱和脂肪酸可降低"坏"胆固醇。
2. 预防糖尿病：全谷物和豆类消化吸收慢，有助于稳定血糖。
3. 延缓认知衰退：蔬菜水果中的多酚类物质可保护神经细胞。

三、中国老年人如何实践地中海饮食

1. 用橄榄油或茶籽油替代部分烹调用油
2. 每天吃500克以上蔬菜、200克水果
3. 主食中粗粮占三分之一以上
4. 每周吃2-3次鱼，多吃豆制品
5. 用坚果替代零食，每天一小把

地中海饮食不是一种严格的节食方案，而是一种可持续的健康生活方式。''',
  ),
];

// ============ 文章列表 ============
const _articles = [
  _Article(
    id: 10,
    title: '家庭血压监测的正确方法，这些细节您做对了吗？',
    summary: '测量前静坐5分钟，袖带位置要与心脏同高...',
    category: '高血压',
    tags: ['高血压'],
    time: '3小时前',
    views: 1024,
    imageAsset: 'assets/images/3.jpg',
    content: '''家庭血压监测是高血压管理的重要环节。以下是正确的测量方法。

一、选择合适的血压计
建议使用经过国际标准认证的上臂式电子血压计，不推荐手腕式或手指式血压计。

二、测量前的准备
1. 测量前30分钟内不要吸烟、喝咖啡或浓茶
2. 排空膀胱，保持心情平静
3. 在有靠背的椅子上静坐休息至少5分钟
4. 测量过程中保持安静，不要说话

三、正确的测量姿势
1. 袖带下缘距肘窝约2-3厘米
2. 袖带松紧以能放入一个手指为宜
3. 袖带中心与心脏保持在同一水平高度

四、测量时间与频率
建议每天早晚各测量一次。每次测量2-3遍，每遍间隔1-2分钟，取平均值记录。

五、记录血压日志
记下每次测量的日期、时间、收缩压、舒张压和心率。复诊时带给医生参考。''',
  ),
  _Article(
    id: 60,
    title: '年过六十，这五种运动最适合您，既安全又有效',
    summary: '太极拳、快走、游泳、瑜伽、力量训练...',
    category: '运动',
    tags: ['运动', '养生'],
    time: '5小时前',
    views: 3456,
    isHot: true,
    imageAsset: 'assets/images/4.jpg',
    content: '''运动是最好的"长寿药"，但对于60岁以上的老年人来说，选择合适的运动方式至关重要。

一、太极拳——老年人运动首选
太极拳动作柔和缓慢，强调意念引导动作。好处：增强下肢力量和平衡能力，减少跌倒风险；改善心肺功能，降低血压。

二、快走——最简单有效的有氧运动
快走是门槛最低的运动，不需要特殊器材。速度以"微喘但能说话"为宜，大约每分钟100-120步。建议每天30-45分钟。

三、游泳——关节友好的全身运动
水的浮力可以减轻关节负重，特别适合膝关节不好或体重偏重的老人。建议每周2-3次，每次30分钟。

四、瑜伽——柔韧与力量的结合
适合老年人的是温和的哈他瑜伽或椅子瑜伽。好处：提高柔韧性和关节活动度、增强核心力量。

五、轻量力量训练——维持肌肉不衰老
动作推荐：靠墙静蹲、弹力带划船、坐姿腿屈伸。每周2次，每次20-30分钟。''',
  ),
  _Article(
    id: 70,
    title: '降压药什么时候吃效果最好？医生给出明确建议',
    summary: '多数降压药建议早晨服用，但具体情况因人而异...',
    category: '用药',
    tags: ['用药', '高血压'],
    time: '昨天',
    views: 2100,
    imageAsset: 'assets/images/5.jpg',
    content: '''"降压药到底是早上吃还是晚上吃？"答案是：因人而异。

一、大多数人的血压规律
正常人的血压存在"两峰一谷"的昼夜节律：早晨6:00-10:00第一个高峰，下午16:00-18:00第二个高峰，夜间2:00-3:00最低谷。

二、不同类型降压药的服用时间
1. 长效降压药（一天一次）：建议早晨固定时间服用
2. 中短效降压药（一天2-3次）：按医生要求的次数和时间
3. 利尿剂：建议早晨服用，避免夜间频繁起夜

三、服用降压药的重要提醒
1. 固定时间：每天在同一时间服药
2. 整片吞服：控释片、缓释片不要掰开或嚼碎
3. 不要随意换时间
4. 漏服处理：不要一次吃两顿的量
5. 定期监测血压''',
  ),
  _Article(
    id: 20,
    title: '糖尿病患者早餐吃什么？营养师推荐这7种搭配',
    summary: '控制血糖从早餐开始，合理搭配蛋白质和膳食纤维...',
    category: '糖尿病',
    tags: ['糖尿病', '饮食'],
    time: '昨天',
    views: 1567,
    imageAsset: 'assets/images/6.jpg',
    content: '''早餐是一天中最重要的一餐，对糖尿病患者来说更是如此。

一、糖尿病早餐的"三要三不要"
三要：要有优质蛋白质、要有膳食纤维、要有适量碳水化合物
三不要：不要只吃主食、不要喝含糖饮料、不要吃油炸食品

二、营养师推荐的7种早餐搭配
搭配一：全麦馒头1个 + 水煮蛋1个 + 纯牛奶200ml + 凉拌黄瓜
搭配二：燕麦粥（燕麦30g）+ 煮鸡蛋1个 + 圣女果100g
搭配三：杂粮煎饼（少油）+ 无糖豆浆250ml + 煮青菜
搭配四：全麦面包2片 + 煎蛋1个 + 番茄生菜沙拉
搭配五：荞麦面条（干重60g）+ 鸡丝 + 青菜
搭配六：蒸红薯100g + 牛奶200ml + 水煮蛋 + 核桃2个
搭配七：豆腐脑（咸）+ 杂粮小馒头1个 + 凉拌木耳

三、早餐的进食顺序
先吃蔬菜和蛋白质，再吃主食。这个顺序可以延缓碳水化合物的吸收速度。''',
  ),
  _Article(
    id: 30,
    title: '心脏不好的老人，日常注意这6件事，远离心梗风险',
    summary: '规律服药、控制情绪、适度运动、定期复查...',
    category: '心脏病',
    tags: ['心脏病'],
    time: '2天前',
    views: 890,
    imageAsset: 'assets/images/7.jpg',
    content: '''心脏疾病是威胁老年人健康的首要杀手，但通过日常生活中的科学管理，可以大大降低心梗风险。

一、严格遵医嘱服药
冠心病、心力衰竭患者需要长期服药，切不可自行停药或减量。

二、控制危险因素
1. 血压：控制在140/90mmHg以下
2. 血脂：低密度脂蛋白胆固醇控制在1.8mmol/L以下
3. 血糖：空腹血糖控制在7.0mmol/L以下

三、保持情绪稳定
情绪激动是诱发心梗的重要因素。老年人要学会调节情绪。

四、合理饮食
坚持低盐（每日<5克）、低脂、低糖饮食。多吃蔬菜水果、全谷物、鱼类。

五、适度运动
在病情稳定的前提下，每天进行30分钟中等强度运动，如散步、太极拳。

六、识别危险信号
出现胸痛胸闷持续超过15分钟、疼痛向左肩后背放射、伴有大汗恶心等症状要立即就医。''',
  ),
];

// ============ 主页面 Widget ============
class HealthInfoPage extends StatefulWidget {
  const HealthInfoPage({super.key});

  @override
  State<HealthInfoPage> createState() => _HealthInfoPageState();
}

class _HealthInfoPageState extends State<HealthInfoPage> {
  String _selectedCategory = '全部';
  _Article? _selectedArticle;
  bool _isLiked = false;
  bool _isFavorited = false;

  List<_Article> get _filteredArticles {
    if (_selectedCategory == '全部') return _articles.toList();
    return _articles.where((a) => a.category == _selectedCategory).toList();
  }

  List<_Article> get _filteredFeatured {
    if (_selectedCategory == '全部') return _featuredArticles.toList();
    return _featuredArticles
        .where((a) => a.category == _selectedCategory)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    // 详情页模式
    if (_selectedArticle != null) {
      return _buildDetailPage();
    }
    // 列表模式
    return _buildListPage();
  }

  // ========== 列表页 ==========
  Widget _buildListPage() {
    return Container(
      color: _HColors.warmBg,
      child: SafeArea(
        child: Column(
          children: [
            _buildListHeader(),
            _buildCategoryTabs(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                child: Column(
                  children: [
                    _buildFeaturedSection(),
                    const SizedBox(height: 24),
                    _buildArticleListSection(),
                    const SizedBox(height: 20),
                    _buildLoadMoreButton(),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: const BoxDecoration(
        color: _HColors.warmBg,
        border: Border(
          bottom: BorderSide(color: _HColors.dividerLight),
        ),
      ),
      child: Row(
        children: [
          _iconBtn(Icons.arrow_back, color: _HColors.textPrimary, onTap: () {}),
          const Spacer(),
          const Text(
            '健康资讯',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: _HColors.textPrimary,
              letterSpacing: 1,
            ),
          ),
          const Spacer(),
          _iconBtn(Icons.search, color: _HColors.textSecondary, onTap: () {}),
        ],
      ),
    );
  }

  Widget _iconBtn(IconData icon,
      {Color? color, VoidCallback? onTap, double size = 24}) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          child: Icon(icon, color: color ?? _HColors.textPrimary, size: size),
        ),
      ),
    );
  }

  Widget _buildCategoryTabs() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      color: _HColors.warmBg,
      child: SizedBox(
        height: 42,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: _categories.length,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (_, i) {
            final cat = _categories[i];
            final selected = cat == _selectedCategory;
            return GestureDetector(
              onTap: () => setState(() => _selectedCategory = cat),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: selected ? _HColors.brick : _HColors.cardBg,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: selected ? _HColors.brick : _HColors.divider,
                    width: 2,
                  ),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: _HColors.brick.withAlpha(40),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  cat,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: selected ? Colors.white : _HColors.textSecondary,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ========== 推荐文章区 ==========
  Widget _buildFeaturedSection() {
    final featured = _filteredFeatured;
    if (featured.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('今日推荐'),
        const SizedBox(height: 16),
        ...featured.map((a) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _buildFeaturedCard(a),
            )),
      ],
    );
  }

  Widget _buildFeaturedCard(_Article article) {
    return GestureDetector(
      onTap: () => setState(() => _selectedArticle = article),
      child: Container(
        decoration: BoxDecoration(
          color: _HColors.cardBg,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(15),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 图片
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: Stack(
                children: [
                  Image.asset(
                    article.imageAsset,
                    height: 192,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: 192,
                      color: _HColors.warmGray,
                      child: const Center(
                        child: Icon(Icons.image,
                            size: 48, color: Color(0x66555555)),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: article.isRead
                            ? _HColors.textTertiary
                            : _HColors.brick,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        article.isRead ? '已读' : article.category,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // 内容
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    article.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: article.isRead
                          ? _HColors.textTertiary
                          : _HColors.textPrimary,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    article.summary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      color: article.isRead
                          ? _HColors.textTertiary
                          : _HColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: article.tags
                            .map((t) => Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: article.isRead
                                          ? _HColors.warmGray
                                          : _HColors.tagBg,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      t,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: article.isRead
                                            ? _HColors.textTertiary
                                            : _HColors.brick,
                                      ),
                                    ),
                                  ),
                                ))
                            .toList(),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.visibility_outlined,
                              size: 14, color: _HColors.textTertiary),
                          const SizedBox(width: 4),
                          Text(
                            '${article.views}',
                            style: const TextStyle(
                              fontSize: 12, color: _HColors.textTertiary),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            article.time,
                            style: const TextStyle(
                              fontSize: 12, color: _HColors.textTertiary),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ========== 文章列表区 ==========
  Widget _buildArticleListSection() {
    final filtered = _filteredArticles;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('最新资讯'),
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 40),
            alignment: Alignment.center,
            child: const Text(
              '暂无相关文章',
              style: TextStyle(fontSize: 15, color: _HColors.textTertiary),
            ),
          )
        else ...[
          ...filtered.map((a) => _buildArticleItem(a)),
          // 骨架屏加载项
          _buildSkeletonItem(),
        ],
      ],
    );
  }

  Widget _buildArticleItem(_Article article) {
    return GestureDetector(
      onTap: () => setState(() => _selectedArticle = article),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(color: _HColors.dividerLight),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 缩略图
            SizedBox(
              width: 80,
              height: 80,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Stack(
                  children: [
                    Image.asset(
                      article.imageAsset,
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: _HColors.warmGray,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.image,
                            size: 32, color: Color(0x66555555)),
                      ),
                    ),
                    if (article.isHot)
                      Positioned(
                        top: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 5, vertical: 2),
                          decoration: const BoxDecoration(
                            color: _HColors.brick,
                            borderRadius: BorderRadius.only(
                              bottomLeft: Radius.circular(6),
                            ),
                          ),
                          child: const Text(
                            '热门',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 16),
            // 文字内容
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    article.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: _HColors.textPrimary,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    article.summary,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      color: _HColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: article.tags
                            .take(2)
                            .map((t) => Padding(
                                  padding: const EdgeInsets.only(right: 6),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: _HColors.tagBg,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      t,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                        color: _HColors.brick,
                                      ),
                                    ),
                                  ),
                                ))
                            .toList(),
                      ),
                      Text(
                        article.time,
                        style: const TextStyle(
                          fontSize: 12,
                          color: _HColors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkeletonItem() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: _HColors.warmGray,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 14,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: _HColors.warmGray,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  height: 12,
                  width: 200,
                  decoration: BoxDecoration(
                    color: _HColors.warmGray,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      height: 20,
                      width: 48,
                      decoration: BoxDecoration(
                        color: _HColors.warmGray,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    Container(
                      height: 12,
                      width: 64,
                      decoration: BoxDecoration(
                        color: _HColors.warmGray,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadMoreButton() {
    return Center(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: _HColors.brick.withAlpha(77),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: () {},
          style: ElevatedButton.styleFrom(
            backgroundColor: _HColors.brick,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 0,
          ),
          child: const Text(
            '加载更多',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }

  // ========== 详情页 ==========
  Widget _buildDetailPage() {
    final article = _selectedArticle!;
    return Container(
      color: _HColors.warmBg,
      child: SafeArea(
        child: Column(
          children: [
            // 顶部导航
            _buildDetailHeader(),
            // 可滚动内容
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _buildDetailContent(article),
                    _buildDetailActions(),
                    _buildRelatedSection(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: const BoxDecoration(
        color: _HColors.warmBg,
        border: Border(
          bottom: BorderSide(color: _HColors.dividerLight),
        ),
      ),
      child: Row(
        children: [
          _iconBtn(Icons.arrow_back,
              color: _HColors.textPrimary,
              onTap: () => setState(() => _selectedArticle = null)),
          const Spacer(),
          _iconBtn(
            _isFavorited ? Icons.bookmark : Icons.bookmark_border,
            color: _isFavorited ? _HColors.brick : _HColors.textSecondary,
            onTap: () => setState(() => _isFavorited = !_isFavorited),
          ),
          const SizedBox(width: 8),
          _iconBtn(Icons.share,
              color: _HColors.textSecondary, onTap: () {}),
        ],
      ),
    );
  }

  Widget _buildDetailContent(_Article article) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 标题
          Text(
            article.title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: _HColors.textPrimary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          // 作者行
          Container(
            padding: const EdgeInsets.only(bottom: 20),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: _HColors.dividerLight),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: _HColors.brick.withAlpha(25),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.person,
                      color: _HColors.brick, size: 22),
                ),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '颐养健康专家',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: _HColors.textPrimary,
                      ),
                    ),
                    Text(
                      '2024年3月15日 · 阅读 2,358',
                      style: TextStyle(
                        fontSize: 12,
                        color: _HColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // 封面图
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(
              article.imageAsset,
              height: 220,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                height: 220,
                decoration: BoxDecoration(
                  color: _HColors.warmGray,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Center(
                  child: Icon(Icons.image, size: 48, color: Color(0x66555555)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          // 正文
          Text(
            article.content.isNotEmpty ? article.content : '暂无详细内容',
            style: const TextStyle(
              fontSize: 17,
              color: _HColors.textPrimary,
              height: 1.8,
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildDetailActions() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(vertical: 24),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: _HColors.dividerLight),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _actionColumn(
            icon: _isLiked ? Icons.thumb_up : Icons.thumb_up_outlined,
            label: _isLiked ? '已赞' : '点赞',
            isActive: _isLiked,
            onTap: () => setState(() => _isLiked = !_isLiked),
          ),
          const SizedBox(width: 40),
          _actionColumn(
            icon: _isFavorited ? Icons.bookmark : Icons.bookmark_border,
            label: _isFavorited ? '已收藏' : '收藏',
            isActive: _isFavorited,
            onTap: () => setState(() => _isFavorited = !_isFavorited),
          ),
        ],
      ),
    );
  }

  Widget _actionColumn({
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 28,
              color: isActive ? _HColors.brick : _HColors.textTertiary,
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: isActive ? _HColors.brick : _HColors.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ========== 相关推荐 ==========
  Widget _buildRelatedSection() {
    return Container(
      color: _HColors.warmBg2,
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('相关推荐'),
          const SizedBox(height: 12),
          _buildRelatedItem(
            '春季多吃这5种蔬菜，帮您增强免疫力',
            '饮食',
            '1天前',
            'assets/images/8.jpg',
          ),
          const SizedBox(height: 12),
          _buildRelatedItem(
            '太极拳入门：适合老年人的基础动作教学',
            '运动',
            '2天前',
            'assets/images/22.jpg',
          ),
        ],
      ),
    );
  }

  Widget _buildRelatedItem(
      String title, String tag, String time, String imageAsset) {
    return Container(
      decoration: BoxDecoration(
        color: _HColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(12),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {},
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    imageAsset,
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: _HColors.warmGray,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.image,
                          size: 24, color: Color(0x66555555)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: _HColors.textPrimary,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: _HColors.tagBg,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              tag,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: _HColors.brick,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            time,
                            style: const TextStyle(
                              fontSize: 12,
                              color: _HColors.textTertiary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: _HColors.brick,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: _HColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
