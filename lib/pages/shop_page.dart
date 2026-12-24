import 'package:flutter/material.dart';
import '../theme.dart';
import '../widgets/photo_viewer.dart';

class ShopPage extends StatefulWidget {
  const ShopPage({super.key, required this.onHome, required this.onAsk});

  final VoidCallback onHome;
  final VoidCallback onAsk;

  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  int _selectedCategory = 0;
  final Set<String> _favorites = <String>{};
  _Product? _openProductDetail;

  List<_Product> get _filteredProducts {
    final category = _categories[_selectedCategory].name;
    final filtered = _selectedCategory == 0
        ? List<_Product>.of(_products)
        : _products.where((product) => product.category == category).toList();
    // «پیشنهاد لاویک» paid boost: badged products first, order kept otherwise.
    final indexed = filtered.asMap().entries.toList()
      ..sort((a, b) {
        final boost = (b.value.isLavikPick ? 1 : 0) -
            (a.value.isLavikPick ? 1 : 0);
        return boost != 0 ? boost : a.key.compareTo(b.key);
      });
    return indexed.map((e) => e.value).toList();
  }

  void _toggleFavorite(_Product product) {
    setState(() {
      if (_favorites.contains(product.id)) {
        _favorites.remove(product.id);
      } else {
        _favorites.add(product.id);
      }
    });
  }

  void _openProduct(_Product product) {
    setState(() {
      _openProductDetail = product;
    });
  }

  void _closeProduct() {
    setState(() {
      _openProductDetail = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final openProduct = _openProductDetail;
    if (openProduct != null) {
      return WillPopScope(
        onWillPop: () async {
          _closeProduct();
          return false;
        },
        child: _ProductDetailPage(
          key: ValueKey<String>(openProduct.id),
          product: openProduct,
          onAsk: widget.onAsk,
          onOpenProduct: _openProduct,
          isFavorite: _favorites.contains(openProduct.id),
          onBack: _closeProduct,
          onFavoriteChanged: (value) {
            setState(() {
              if (value) {
                _favorites.add(openProduct.id);
              } else {
                _favorites.remove(openProduct.id);
              }
            });
          },
        ),
      );
    }

    final products = _filteredProducts;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: ColoredBox(
        color: Ui.background,
        child: Stack(
          children: [
            const Positioned.fill(
              child: _ShopBackground(),
            ),
            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  const _ShopHeader(),
                  _CategoryRow(
                    selectedIndex: _selectedCategory,
                    onSelected: (index) {
                      if (_selectedCategory == index) return;

                      setState(() {
                        _selectedCategory = index;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: products.isEmpty
                        ? _EmptyCategory(
                            category: _categories[_selectedCategory],
                          )
                        : ListView.separated(
                            key: ValueKey<int>(_selectedCategory),
                            physics: const BouncingScrollPhysics(
                              parent: AlwaysScrollableScrollPhysics(),
                            ),
                            padding: EdgeInsets.fromLTRB(
                              16,
                              2,
                              16,
                              124 + MediaQuery.of(context).padding.bottom,
                            ),
                            itemCount: products.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final product = products[index];

                              return _ProductCard(
                                product: product,
                                isFavorite: _favorites.contains(product.id),
                                onTap: () => _openProduct(product),
                                onFavoriteTap: () => _toggleFavorite(product),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShopHeader extends StatelessWidget {
  const _ShopHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 48,
                height: 48,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Ui.light,
                      ),
                    ),
                    Icon(
                      Icons.card_giftcard_outlined,
                      size: 31,
                      color: Ui.ruby,
                    ),
                    Positioned(
                      top: 1,
                      right: 0,
                      child: Icon(
                        Icons.auto_awesome_rounded,
                        size: 12,
                        color: Ui.rose,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 7),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'چی بخرم',
                    maxLines: 1,
                    style: Ui.hero,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const _SubtitleDecoration(),
              const SizedBox(width: 9),
              Flexible(
                child: Text(
                  'برای هر مناسبت، یک هدیه‌ی خوب پیدا کن',
                  textAlign: TextAlign.center,
                  style: Ui.note.copyWith(
                    height: 1.7,
                  ),
                ),
              ),
              const SizedBox(width: 9),
              const _SubtitleDecoration(),
            ],
          ),
        ],
      ),
    );
  }
}

class _SubtitleDecoration extends StatelessWidget {
  const _SubtitleDecoration();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 4,
          height: 4,
          decoration: BoxDecoration(
            color: Ui.blush,
            shape: BoxShape.circle,
          ),
        ),
        Container(
          width: 17,
          height: 1,
          color: Ui.soft,
        ),
        Container(
          width: 4,
          height: 4,
          decoration: BoxDecoration(
            color: Ui.blush,
            shape: BoxShape.circle,
          ),
        ),
      ],
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 5),
      child: Row(
        children: List.generate(
          _categories.length,
          (index) {
            final category = _categories[index];

            return Padding(
              padding: EdgeInsetsDirectional.only(
                end: index == _categories.length - 1 ? 0 : 8,
              ),
              child: _CategoryChip(
                category: category,
                selected: selectedIndex == index,
                onTap: () => onSelected(index),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final _ShopCategory category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(18);

    return Semantics(
      button: true,
      selected: selected,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        constraints: const BoxConstraints(
          minWidth: 62,
          minHeight: 72,
        ),
        decoration: BoxDecoration(
          color: selected ? Ui.primary : Ui.white,
          gradient: selected ? Ui.accent : null,
          borderRadius: radius,
          border: Border.all(
            color: selected ? Ui.primary : Ui.stroke,
            width: 1,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: Ui.primary.withAlpha(40),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Ui.soft.withAlpha(45),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            splashColor: Ui.rose.withAlpha(45),
            highlightColor: Ui.soft.withAlpha(35),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    category.icon,
                    size: 23,
                    color: selected ? Ui.white : Ui.ruby,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    category.name,
                    maxLines: 1,
                    style: Ui.label.copyWith(
                      color: selected ? Ui.white : Ui.ink,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.isFavorite,
    required this.onTap,
    required this.onFavoriteTap,
  });

  final _Product product;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(24);

    return DecoratedBox(
      decoration: Ui.panel(),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          splashColor: Ui.soft.withAlpha(65),
          highlightColor: Ui.light.withAlpha(100),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final imageWidth =
                  (constraints.maxWidth * 0.37).clamp(100.0, 136.0).toDouble();

              return Stack(
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: 132,
                    ),
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: 14,
                        left: imageWidth + 12,
                        top: 10,
                        bottom: 11,
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (product.isLavikPick) ...[
                              const _LavikBadge(),
                              const SizedBox(height: 5),
                            ],
                            Text(
                              product.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Ui.title.copyWith(
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              product.shortDescription,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Ui.note.copyWith(
                                height: 1.6,
                              ),
                            ),
                            const SizedBox(height: 8),
                            _PricePill(
                              price: product.price,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 1,
                    bottom: 1,
                    left: 1,
                    width: imageWidth,
                    child: ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(23),
                        bottomLeft: Radius.circular(23),
                        topRight: Radius.circular(16),
                        bottomRight: Radius.circular(16),
                      ),
                      child: Hero(
                        tag: 'shop-product-${product.id}',
                        child: _ProductImage(
                          product: product,
                          fallbackSize: 39,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 5,
                    top: 5,
                    child: _FavoriteButton(
                      isFavorite: isFavorite,
                      onTap: onFavoriteTap,
                      compact: true,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ProductImage extends StatelessWidget {
  const _ProductImage({
    required this.product,
    required this.fallbackSize,
    this.imagePath,
  });

  final _Product product;
  final double fallbackSize;
  final String? imagePath;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      imagePath ?? product.image,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      alignment: Alignment.center,
      filterQuality: FilterQuality.medium,
      semanticLabel: product.name,
      errorBuilder: (context, error, stackTrace) {
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [
                Ui.pearl,
                Ui.light,
                Ui.pink,
              ],
            ),
          ),
          child: Center(
            child: Icon(
              product.icon,
              color: Ui.rose,
              size: fallbackSize,
            ),
          ),
        );
      },
    );
  }
}

class _CategoryLabel extends StatelessWidget {
  const _CategoryLabel({
    required this.text,
  });

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: Ui.light,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Ui.label.copyWith(
          color: Ui.wine,
          height: 1.5,
        ),
      ),
    );
  }
}

class _FeatureChip extends StatelessWidget {
  const _FeatureChip({
    required this.text,
  });

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: Ui.pink,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: Ui.soft,
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.check_rounded,
            size: 14,
            color: Ui.ruby,
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Ui.label.copyWith(
                color: Ui.ink,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PricePill extends StatelessWidget {
  const _PricePill({
    required this.price,
  });

  final String price;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: Ui.pink,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        price,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Ui.action.copyWith(
          color: Ui.primary,
          height: 1.5,
        ),
      ),
    );
  }
}

class _FavoriteButton extends StatelessWidget {
  const _FavoriteButton({
    required this.isFavorite,
    required this.onTap,
    this.compact = false,
  });

  final bool isFavorite;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final diameter = compact ? 32.0 : 42.0;
    final iconSize = compact ? 19.0 : 23.0;

    return Semantics(
      button: true,
      toggled: isFavorite,
      label: isFavorite ? 'حذف از علاقه‌مندی‌ها' : 'افزودن به علاقه‌مندی‌ها',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: compact ? 40 : 48,
          height: compact ? 40 : 48,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: diameter,
              height: diameter,
              decoration: BoxDecoration(
                color: isFavorite ? Ui.light : Ui.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isFavorite ? Ui.soft : Ui.stroke,
                  width: 0.8,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Ui.ink.withAlpha(17),
                    blurRadius: 9,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  transitionBuilder: (child, animation) {
                    return ScaleTransition(
                      scale: animation,
                      child: child,
                    );
                  },
                  child: Icon(
                    isFavorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    key: ValueKey<bool>(isFavorite),
                    size: iconSize,
                    color: isFavorite ? Ui.primary : Ui.ruby,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyCategory extends StatelessWidget {
  const _EmptyCategory({
    required this.category,
  });

  final _ShopCategory category;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 100),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: Ui.light,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Ui.soft,
                ),
              ),
              child: Icon(
                category.icon,
                size: 38,
                color: Ui.ruby,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'هنوز محصولی در این دسته نیست',
              textAlign: TextAlign.center,
              style: Ui.body.copyWith(
                color: Ui.muted,
                height: 1.8,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductDetailPage extends StatefulWidget {
  const _ProductDetailPage({
    super.key,
    required this.product,
    required this.isFavorite,
    required this.onFavoriteChanged,
    required this.onBack,
    required this.onAsk,
    required this.onOpenProduct,
  });

  final _Product product;
  final bool isFavorite;
  final ValueChanged<bool> onFavoriteChanged;
  final VoidCallback onBack;
  final VoidCallback onAsk;
  final ValueChanged<_Product> onOpenProduct;

  @override
  State<_ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<_ProductDetailPage> {
  late bool _isFavorite;
  late List<_Review> _reviews;

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.isFavorite;
    _reviews = List<_Review>.of(widget.product.reviews);
  }

  @override
  void didUpdateWidget(_ProductDetailPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.product.id != widget.product.id) {
      _isFavorite = widget.isFavorite;
      _reviews = List<_Review>.of(widget.product.reviews);
    }
  }

  void _toggleFavorite() {
    setState(() {
      _isFavorite = !_isFavorite;
    });

    widget.onFavoriteChanged(_isFavorite);
  }

  Future<void> _openReviewForm() async {
    final review = await showModalBottomSheet<_Review>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _ReviewFormSheet(),
    );
    if (review == null || !mounted) return;
    setState(() => _reviews = [review, ..._reviews]);
    _showMessage('نظرت ثبت شد');
  }

  void _showMessage(String message) {
    final messenger = ScaffoldMessenger.of(context);

    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          message,
          textDirection: TextDirection.rtl,
          textAlign: TextAlign.center,
          style: Ui.body.copyWith(
            color: Ui.white,
          ),
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Ui.ink,
        elevation: 2,
        duration: const Duration(seconds: 2),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: ColoredBox(
        color: Ui.background,
        child: Stack(
          children: [
            const Positioned.fill(
              child: _ShopBackground(),
            ),
            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _DetailPhoto(
                            product: product,
                            isFavorite: _isFavorite,
                            onFavoriteTap: _toggleFavorite,
                            onBack: widget.onBack,
                            onShare: () => _showMessage('به‌زودی'),
                          ),
                          const SizedBox(height: 18),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
                            decoration: Ui.panel(),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  product.name,
                                  style: Ui.heading.copyWith(
                                    height: 1.6,
                                  ),
                                ),
                                if (product.isLavikPick) ...[
                                  const SizedBox(height: 8),
                                  const _LavikBadge(),
                                ],
                                const SizedBox(height: 8),
                                _RatingRow(product: product),
                                const SizedBox(height: 10),
                                _CategoryLabel(
                                  text: product.category,
                                ),
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 15,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Ui.light,
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  child: Text(
                                    product.price,
                                    style: Ui.heading.copyWith(
                                      color: Ui.primary,
                                      height: 1.5,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 18),
                                Divider(
                                  height: 1,
                                  thickness: 1,
                                  color: Ui.stroke,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  product.fullDescription,
                                  textAlign: TextAlign.start,
                                  style: Ui.body.copyWith(
                                    height: 2,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: product.features
                                      .map(
                                        (feature) => _FeatureChip(
                                          text: feature,
                                        ),
                                      )
                                      .toList(),
                                ),
                                const SizedBox(height: 20),
                                Row(
                                  children: [
                                    Container(
                                      width: 38,
                                      height: 38,
                                      decoration: BoxDecoration(
                                        color: Ui.light,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        Icons.storefront_outlined,
                                        size: 21,
                                        color: Ui.ruby,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        product.seller,
                                        style: Ui.title.copyWith(
                                          fontSize: 14,
                                          height: 1.6,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 18),
                                _AskButton(onTap: widget.onAsk),
                                const SizedBox(height: 20),
                                Divider(
                                  height: 1,
                                  thickness: 1,
                                  color: Ui.stroke,
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  'نظر خریداران',
                                  textAlign: TextAlign.right,
                                  style: Ui.heading.copyWith(
                                    color: Ui.ink,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                // Demo reviews until real reviews connect.
                                for (int index = 0;
                                    index < _reviews.length;
                                    index++) ...[
                                  if (index != 0)
                                    const SizedBox(height: 10),
                                  _ReviewTile(
                                    review: _reviews[index],
                                  ),
                                ],
                                const SizedBox(height: 14),
                                _WriteReviewButton(
                                  onTap: _openReviewForm,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          _SimilarProducts(
                            product: product,
                            onTap: widget.onOpenProduct,
                          ),
                        ],
                      ),
                    ),
                  ),
                  _StoreButton(
                    onTap: () => _showMessage(
                      'لینک فروشنده به‌زودی وصل می‌شود',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailPhoto extends StatefulWidget {
  const _DetailPhoto({
    required this.product,
    required this.isFavorite,
    required this.onFavoriteTap,
    required this.onBack,
    required this.onShare,
  });

  final _Product product;
  final bool isFavorite;
  final VoidCallback onFavoriteTap;
  final VoidCallback onBack;
  final VoidCallback onShare;

  @override
  State<_DetailPhoto> createState() => _DetailPhotoState();
}

class _DetailPhotoState extends State<_DetailPhoto> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final images = product.images;

    return Container(
      width: double.infinity,
      height: 320,
      decoration: Ui.panel(),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Padding(
            padding: const EdgeInsets.all(1),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(23),
              child: PageView.builder(
                key: const ValueKey<String>('shop-gallery'),
                itemCount: images.length,
                onPageChanged: (index) => setState(() => _page = index),
                itemBuilder: (context, index) {
                  final image = _ProductImage(
                    product: product,
                    fallbackSize: 76,
                    imagePath: images[index],
                  );
                  final tappable = GestureDetector(
                    key: ValueKey<String>('shop-photo-$index'),
                    onTap: () => showPhotoViewer(
                      context,
                      images: images,
                      initialIndex: index,
                      fallbackIcon: product.icon,
                    ),
                    child: image,
                  );
                  if (index == 0) {
                    return Hero(
                      tag: 'shop-product-${product.id}',
                      child: tappable,
                    );
                  }
                  return tappable;
                },
              ),
            ),
          ),
          if (images.length > 1)
            Positioned(
              bottom: 12,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(images.length, (index) {
                  final active = index == _page;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: active ? 18 : 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: active ? Ui.primary : Ui.white.withAlpha(200),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Ui.soft, width: 0.6),
                    ),
                  );
                }),
              ),
            ),
          Positioned(
            top: 10,
            right: 10,
            child: _PhotoActionButton(
              label: 'بازگشت',
              onTap: widget.onBack,
              child: RotatedBox(
                quarterTurns: 2,
                child: Icon(
                  Icons.arrow_back_rounded,
                  textDirection: TextDirection.ltr,
                  color: Ui.ink,
                  size: 23,
                ),
              ),
            ),
          ),
          Positioned(
            top: 10,
            left: 10,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _FavoriteButton(
                  isFavorite: widget.isFavorite,
                  onTap: widget.onFavoriteTap,
                ),
                const SizedBox(height: 5),
                _PhotoActionButton(
                  label: 'اشتراک‌گذاری',
                  onTap: widget.onShare,
                  child: Icon(
                    Icons.share_outlined,
                    color: Ui.ruby,
                    size: 21,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoActionButton extends StatelessWidget {
  const _PhotoActionButton({
    required this.label,
    required this.onTap,
    required this.child,
  });

  final String label;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: SizedBox(
        width: 48,
        height: 48,
        child: Center(
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Ui.white,
              shape: BoxShape.circle,
              border: Border.all(
                color: Ui.stroke,
                width: 0.8,
              ),
              boxShadow: [
                BoxShadow(
                  color: Ui.ink.withAlpha(17),
                  blurRadius: 9,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              shape: const CircleBorder(),
              child: InkWell(
                onTap: onTap,
                customBorder: const CircleBorder(),
                splashColor: Ui.soft.withAlpha(90),
                child: Center(
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StoreButton extends StatelessWidget {
  const _StoreButton({
    required this.onTap,
  });

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16);

    return ColoredBox(
      color: Ui.background,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: Container(
            width: double.infinity,
            height: 54,
            decoration: BoxDecoration(
              gradient: Ui.accent,
              borderRadius: radius,
              boxShadow: [
                BoxShadow(
                  color: Ui.primary.withAlpha(45),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: radius,
              child: InkWell(
                onTap: onTap,
                borderRadius: radius,
                splashColor: Ui.white.withAlpha(45),
                highlightColor: Ui.white.withAlpha(20),
                child: Center(
                  child: Text(
                    'رفتن به فروشگاه',
                    style: Ui.button,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}


class _LavikBadge extends StatelessWidget {
  const _LavikBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        gradient: Ui.accent,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.auto_awesome_rounded, size: 12, color: Ui.white),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              'پیشنهاد لاویک',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Ui.label.copyWith(color: Ui.white, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _RatingRow extends StatelessWidget {
  const _RatingRow({required this.product});

  final _Product product;

  @override
  Widget build(BuildContext context) {
    // Demo rating until real reviews connect.
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 5; i++)
          Icon(
            i < product.rating.round()
                ? Icons.star_rounded
                : Icons.star_border_rounded,
            size: 18,
            color: Ui.primary,
          ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            '${product.ratingLabel} (${product.reviewCountLabel} نظر)',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Ui.note.copyWith(height: 1.6),
          ),
        ),
      ],
    );
  }
}

class _AskButton extends StatelessWidget {
  const _AskButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16);
    return Container(
      width: double.infinity,
      height: 50,
      decoration: BoxDecoration(
        color: Ui.light,
        borderRadius: radius,
        border: Border.all(color: Ui.soft),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          splashColor: Ui.soft.withAlpha(90),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.chat_bubble_outline_rounded,
                  size: 20, color: Ui.primary),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'از چی بگم بپرس',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Ui.action.copyWith(fontSize: 14, height: 1.6),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.review});

  final _Review review;

  @override
  Widget build(BuildContext context) {
    const persianDigits = ['۰', '۱', '۲', '۳', '۴', '۵'];
    return Container(
      width: double.infinity,
      decoration: Ui.panel(mini: true),
      padding: const EdgeInsets.all(13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: Ui.tile,
                ),
                child: const Icon(
                  Icons.person_outline_rounded,
                  size: 21,
                  color: Ui.ruby,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  review.name,
                  textAlign: TextAlign.right,
                  style: Ui.title.copyWith(
                    fontSize: 13.5,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                textDirection: TextDirection.ltr,
                children: [
                  const Icon(
                    Icons.star_rounded,
                    size: 17,
                    color: Ui.ruby,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    persianDigits[review.stars.clamp(0, 5)],
                    style: Ui.label.copyWith(
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (review.text.isNotEmpty) ...[
            const SizedBox(height: 9),
            Text(
              review.text,
              textAlign: TextAlign.right,
              style: Ui.body.copyWith(
                fontSize: 12.5,
                height: 1.75,
              ),
            ),
          ],
        ],
      ),
    );
  }
}


class _WriteReviewButton extends StatelessWidget {
  const _WriteReviewButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16);
    return Container(
      width: double.infinity,
      height: 48,
      decoration: BoxDecoration(
        color: Ui.light,
        borderRadius: radius,
        border: Border.all(color: Ui.soft),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          splashColor: Ui.soft.withAlpha(90),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.rate_review_outlined, size: 20, color: Ui.primary),
                const SizedBox(width: 8),
                Text('ثبت نظر', style: Ui.action),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ReviewFormSheet extends StatefulWidget {
  const _ReviewFormSheet();

  @override
  State<_ReviewFormSheet> createState() => _ReviewFormSheetState();
}

class _ReviewFormSheetState extends State<_ReviewFormSheet> {
  int _stars = 0;
  bool _showStarError = false;
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_stars == 0) {
      setState(() => _showStarError = true);
      return;
    }
    Navigator.of(context).pop(
      _Review(name: 'شما', stars: _stars, text: _controller.text.trim()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          decoration: const BoxDecoration(
            color: Ui.background,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Ui.soft,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'ثبت نظر',
                textAlign: TextAlign.right,
                style: Ui.heading.copyWith(
                  color: Ui.ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                textDirection: TextDirection.ltr,
                children: [
                  for (int i = 1; i <= 5; i++)
                    IconButton(
                      onPressed: () => setState(() {
                        _stars = i;
                        _showStarError = false;
                      }),
                      icon: i <= _stars
                          ? const Icon(
                              Icons.star_rounded,
                              size: 34,
                              color: Ui.ruby,
                            )
                          : const Stack(
                              alignment: Alignment.center,
                              children: [
                                Icon(
                                  Icons.star_rounded,
                                  size: 34,
                                  color: Ui.white,
                                ),
                                Icon(
                                  Icons.star_border_rounded,
                                  size: 34,
                                  color: Ui.rose,
                                ),
                              ],
                            ),
                    ),
                ],
              ),
              if (_showStarError) ...[
                const SizedBox(height: 4),
                Text(
                  'اول ستاره بده',
                  textAlign: TextAlign.center,
                  style: Ui.note.copyWith(color: Ui.primary),
                ),
              ],
              const SizedBox(height: 10),
              TextField(
                controller: _controller,
                maxLines: 3,
                textAlign: TextAlign.right,
                style: Ui.body.copyWith(fontSize: 13.5, height: 1.8),
                decoration: InputDecoration(
                  hintText: 'نظرت را بنویس… (اختیاری)',
                  hintStyle: Ui.note,
                  filled: true,
                  fillColor: Ui.white,
                  contentPadding: const EdgeInsets.all(14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Ui.stroke),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Ui.stroke),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Ui.primary),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                height: 52,
                decoration: BoxDecoration(
                  gradient: Ui.accent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    onTap: _submit,
                    borderRadius: BorderRadius.circular(16),
                    child: Center(
                      child: Text('ثبت نظر', style: Ui.button),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SimilarProducts extends StatelessWidget {
  const _SimilarProducts({required this.product, required this.onTap});

  final _Product product;
  final ValueChanged<_Product> onTap;

  @override
  Widget build(BuildContext context) {
    final others = _products.where((p) => p.id != product.id).toList()
      ..sort((a, b) {
        final aSame = a.category == product.category ? 0 : 1;
        final bSame = b.category == product.category ? 0 : 1;
        return aSame.compareTo(bSame);
      });
    if (others.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('محصول‌های مشابه', style: Ui.title.copyWith(height: 1.6)),
        const SizedBox(height: 12),
        SizedBox(
          height: 212,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: others.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final item = others[index];
              final radius = BorderRadius.circular(20);
              return SizedBox(
                width: 140,
                child: DecoratedBox(
                  decoration: Ui.panel(),
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: radius,
                    child: InkWell(
                      onTap: () => onTap(item),
                      borderRadius: radius,
                      splashColor: Ui.soft.withAlpha(65),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(19),
                              topRight: Radius.circular(19),
                            ),
                            child: SizedBox(
                              height: 96,
                              width: double.infinity,
                              child: _ProductImage(
                                product: item,
                                fallbackSize: 34,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: Ui.label.copyWith(height: 1.6),
                                ),
                                const SizedBox(height: 6),
                                _PricePill(price: item.price),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ShopBackground extends StatelessWidget {
  const _ShopBackground();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Ui.background,
                Ui.white,
                Ui.background,
              ],
              stops: const [0, 0.48, 1],
            ),
          ),
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              Positioned(
                top: 51,
                right: 28,
                child: _PatternIcon(
                  icon: Icons.favorite_border_rounded,
                  size: 17,
                  color: Ui.soft.withAlpha(125),
                  angle: -0.17,
                ),
              ),
              Positioned(
                top: 31,
                left: 42,
                child: _PatternIcon(
                  icon: Icons.auto_awesome_rounded,
                  size: 13,
                  color: Ui.blush.withAlpha(110),
                ),
              ),
              Positioned(
                top: 99,
                left: 16,
                child: _PatternIcon(
                  icon: Icons.favorite_border_rounded,
                  size: 12,
                  color: Ui.soft.withAlpha(120),
                  angle: 0.23,
                ),
              ),
              Positioned(
                top: 195,
                right: -12,
                child: _PatternIcon(
                  icon: Icons.favorite_border_rounded,
                  size: 46,
                  color: Ui.soft.withAlpha(55),
                  angle: 0.27,
                ),
              ),
              Positioned(
                top: 270,
                left: 5,
                child: _PatternIcon(
                  icon: Icons.auto_awesome_rounded,
                  size: 13,
                  color: Ui.blush.withAlpha(105),
                ),
              ),
              Positioned(
                top: 420,
                right: 5,
                child: _PatternIcon(
                  icon: Icons.auto_awesome_rounded,
                  size: 11,
                  color: Ui.blush.withAlpha(100),
                ),
              ),
              Positioned(
                bottom: 155,
                left: -8,
                child: _PatternIcon(
                  icon: Icons.favorite_border_rounded,
                  size: 34,
                  color: Ui.soft.withAlpha(65),
                  angle: -0.26,
                ),
              ),
              Positioned(
                bottom: 85,
                right: 16,
                child: _PatternIcon(
                  icon: Icons.card_giftcard_outlined,
                  size: 21,
                  color: Ui.soft.withAlpha(85),
                  angle: 0.12,
                ),
              ),
              Positioned(
                bottom: 42,
                left: 35,
                child: _PatternIcon(
                  icon: Icons.auto_awesome_rounded,
                  size: 14,
                  color: Ui.blush.withAlpha(100),
                ),
              ),
              const Positioned(
                top: 22,
                right: 72,
                child: _PatternDot(size: 3),
              ),
              const Positioned(
                top: 77,
                left: 30,
                child: _PatternDot(size: 5),
              ),
              const Positioned(
                top: 145,
                right: 12,
                child: _PatternDot(size: 4),
              ),
              const Positioned(
                top: 340,
                left: 7,
                child: _PatternDot(size: 5),
              ),
              const Positioned(
                bottom: 240,
                right: 8,
                child: _PatternDot(size: 4),
              ),
              const Positioned(
                bottom: 110,
                left: 12,
                child: _PatternDot(size: 4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PatternIcon extends StatelessWidget {
  const _PatternIcon({
    required this.icon,
    required this.size,
    required this.color,
    this.angle = 0,
  });

  final IconData icon;
  final double size;
  final Color color;
  final double angle;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: Icon(
        icon,
        size: size,
        color: color,
      ),
    );
  }
}

class _PatternDot extends StatelessWidget {
  const _PatternDot({
    required this.size,
  });

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Ui.blush.withAlpha(95),
      ),
    );
  }
}

class _ShopCategory {
  const _ShopCategory({
    required this.name,
    required this.icon,
  });

  final String name;
  final IconData icon;
}

const List<_ShopCategory> _categories = [
  _ShopCategory(
    name: 'همه',
    icon: Icons.grid_view_rounded,
  ),
  _ShopCategory(
    name: 'گل',
    icon: Icons.local_florist_outlined,
  ),
  _ShopCategory(
    name: 'عطر',
    icon: Icons.water_drop_outlined,
  ),
  _ShopCategory(
    name: 'اکسسوری',
    icon: Icons.diamond_outlined,
  ),
  _ShopCategory(
    name: 'ساعت',
    icon: Icons.watch_outlined,
  ),
  _ShopCategory(
    name: 'عینک آفتابی',
    icon: Icons.wb_sunny_outlined,
  ),
  _ShopCategory(
    name: 'کیف و کفش',
    icon: Icons.shopping_bag_outlined,
  ),
  _ShopCategory(
    name: 'لباس',
    icon: Icons.checkroom_outlined,
  ),
  _ShopCategory(
    name: 'لوازم آرایشی',
    icon: Icons.brush_outlined,
  ),
  _ShopCategory(
    name: 'عروسک',
    icon: Icons.toys_outlined,
  ),
  _ShopCategory(
    name: 'خوراکی',
    icon: Icons.cake_outlined,
  ),
  _ShopCategory(
    name: 'خانه و دکوری',
    icon: Icons.chair_outlined,
  ),
  _ShopCategory(
    name: 'گجت و تکنولوژی',
    icon: Icons.headphones_outlined,
  ),
  _ShopCategory(
    name: 'پک کادویی',
    icon: Icons.card_giftcard_outlined,
  ),
  _ShopCategory(
    name: 'هدیه خاص',
    icon: Icons.auto_awesome_outlined,
  ),
  _ShopCategory(
    name: 'سایر',
    icon: Icons.more_horiz_rounded,
  ),
];

class _Product {
  const _Product({
    required this.id,
    required this.name,
    required this.category,
    required this.features,
    required this.price,
    required this.image,
    required this.seller,
    required this.shortDescription,
    required this.fullDescription,
    required this.icon,
    required this.images,
    required this.rating,
    required this.ratingLabel,
    required this.reviewCountLabel,
    required this.reviews,
    this.isLavikPick = false,
  });

  final String id;
  final String name;
  final String category;
  final List<String> features;
  final String price;
  final String image;
  final String seller;
  final String shortDescription;
  final String fullDescription;
  final IconData icon;
  // Demo gallery/rating/reviews until seller photos and real reviews connect.
  final List<String> images;
  final double rating;
  final String ratingLabel;
  final String reviewCountLabel;
  final List<_Review> reviews;
  final bool isLavikPick;
}

class _Review {
  const _Review({required this.name, required this.stars, required this.text});

  final String name;
  final int stars;
  final String text;
}

const List<_Product> _products = [
  _Product(
    id: 'flower',
    name: 'باکس گل رز صورتی',
    category: 'گل',
    features: ['گل تازه', 'کارت پیام', 'بسته‌بندی هدیه', 'ارسال فوری'],
    price: '۴۸۰٬۰۰۰ تومان',
    image: 'assets/images/product_flower.webp',
    seller: 'گل‌فروشی رز',
    shortDescription: 'باکس رز صورتی با روبان، برای یک غافلگیری عاشقانه.',
    fullDescription:
        'رزهای صورتی تازه را با عشق و دقت کنار هم می‌چینیم و با یک روبان ظریف تزئین می‌کنیم. '
        'ترکیب رنگ‌های ملایم این باکس، حس لطیف و عاشقانه‌ای دارد. '
        'برای وقتی که می‌خواهید بدون گفتن حتی یک کلمه، به او بگویید چقدر دوستش دارید.',
    icon: Icons.local_florist_outlined,
    images: [
      'assets/images/product_flower.webp',
      'assets/images/product_necklace.webp',
      'assets/images/product_perfume.webp',
    ],
    rating: 4.8,
    ratingLabel: '۴٫۸',
    reviewCountLabel: '۱۲۴',
    isLavikPick: true,
    reviews: [
      _Review(name: 'سارا', stars: 5, text: 'گل‌ها خیلی تازه و خوش‌بو بودن، دقیقاً مثل عکسش.'),
      _Review(name: 'مریم', stars: 5, text: 'بسته‌بندیش خیلی شیک بود، پارتنرم عاشقش شد.'),
    ],
  ),
  _Product(
    id: 'teddy',
    name: 'عروسک خرسی بزرگ',
    category: 'عروسک',
    features: ['پولیشی نرم', 'قابل شست‌وشو', 'سایز بزرگ', 'بسته‌بندی هدیه'],
    price: '۶۵۰٬۰۰۰ تومان',
    image: 'assets/images/product_teddy.webp',
    seller: 'مغازه‌ی کادویی ماه',
    shortDescription: 'خرس پولیشی نرم با قلب صورتی، هدیه‌ای که بغلش می‌کنند.',
    fullDescription:
        'این خرس بزرگ و دوست‌داشتنی با پارچه‌ی پولیشی نرم و یک قلب صورتی آماده‌ی بغل کردن است. '
        'چهره‌ی شیرین و بافت لطیفش لبخند را به لب می‌آورد. '
        'یک هدیه‌ی بامزه برای تولد کسی که دوست دارید همیشه یاد شما بیفتد.',
    icon: Icons.toys_outlined,
    images: [
      'assets/images/product_teddy.webp',
      'assets/images/product_flower.webp',
      'assets/images/product_necklace.webp',
    ],
    rating: 4.6,
    ratingLabel: '۴٫۶',
    reviewCountLabel: '۸۹',
    reviews: [
      _Review(name: 'نگار', stars: 5, text: 'خیلی نرم و بزرگه، از عکسش هم قشنگ‌تره.'),
      _Review(name: 'الهه', stars: 4, text: 'کیفیتش خوبه، فقط کاش رنگ‌های دیگه هم داشت.'),
    ],
  ),
  _Product(
    id: 'perfume',
    name: 'عطر زنانه‌ی ملایم',
    category: 'عطر',
    features: ['رایحه ملایم', 'ماندگاری بالا', 'مناسب استفاده روزانه', 'بسته‌بندی هدیه'],
    price: '۱٬۳۵۰٬۰۰۰ تومان',
    image: 'assets/images/product_perfume.webp',
    seller: 'عطر و ادکلن بهار',
    shortDescription: 'رایحه‌ای ملایم و ماندگار برای هر روز.',
    fullDescription:
        'اگر به دنبال عطری لطیف و دلنشین هستید، این رایحه را برایتان انتخاب کرده‌ایم. '
        'ترکیب ملایم نت‌های گلی، حس تازگی و آرامش را در طول روز همراهتان می‌کند. '
        'هدیه‌ای برای سالگردتان که با هر بار استفاده، خاطره‌ای شیرین را زنده می‌کند.',
    icon: Icons.water_drop_outlined,
    images: [
      'assets/images/product_perfume.webp',
      'assets/images/product_flower.webp',
      'assets/images/product_teddy.webp',
    ],
    rating: 4.7,
    ratingLabel: '۴٫۷',
    reviewCountLabel: '۱۵۶',
    reviews: [
      _Review(name: 'زهرا', stars: 5, text: 'بوش ملایم و شیکه، ماندگاریش هم خوبه.'),
      _Review(name: 'فاطمه', stars: 4, text: 'برای هدیه گرفتم، خیلی خوشش اومد.'),
    ],
  ),
  _Product(
    id: 'necklace',
    name: 'گردنبند قلب طلایی',
    category: 'اکسسوری',
    features: ['ضدحساسیت', 'رنگ ثابت', 'جعبه هدیه', 'کارت پیام'],
    price: '۹۸۰٬۰۰۰ تومان',
    image: 'assets/images/product_necklace.webp',
    seller: 'اکسسوری لاله',
    shortDescription: 'پلاک قلب ظریف با زنجیر باریک، ساده و شیک.',
    fullDescription:
        'این گردنبند با پلاک قلب طلایی‌رنگ و زنجیر باریکش برای دوستداران زیورآلات ظریف طراحی شده است. '
        'ظاهر ساده و شیک آن به‌راحتی با استایل روزمره و لباس‌های مهمانی هماهنگ می‌شود. '
        'یادگاری کوچکی از یک عشق بزرگ، برای کسی که همیشه در قلب شماست.',
    icon: Icons.diamond_outlined,
    images: [
      'assets/images/product_necklace.webp',
      'assets/images/product_perfume.webp',
      'assets/images/product_flower.webp',
    ],
    rating: 4.9,
    ratingLabel: '۴٫۹',
    reviewCountLabel: '۲۰۳',
    isLavikPick: true,
    reviews: [
      _Review(name: 'ریحانه', stars: 5, text: 'خیلی ظریف و قشنگه، رنگش هم ثابت مونده.'),
      _Review(name: 'درسا', stars: 5, text: 'جعبه‌اش برای هدیه عالی بود.'),
    ],
  ),
];
