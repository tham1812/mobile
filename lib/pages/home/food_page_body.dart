import 'package:dots_indicator/dots_indicator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application/controllers/popular_product_controller.dart';
import 'package:flutter_application/controllers/recommended_product_controller.dart';
import 'package:flutter_application/models/products_model.dart';
import 'package:flutter_application/routes/route_helper.dart';
import 'package:flutter_application/utils/app_constants.dart';
import 'package:flutter_application/utils/colors.dart';
import 'package:flutter_application/utils/dimensions.dart';
import 'package:flutter_application/widgets/app_column.dart';
import 'package:flutter_application/widgets/big_text.dart';
import 'package:flutter_application/widgets/icon_and_text_widget.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class FoodPageBody extends StatefulWidget {
  final String searchQuery; // ← nhận query từ MainFoodPage

  const FoodPageBody({super.key, this.searchQuery = ''});

  @override
  State<FoodPageBody> createState() => _FoodPageBodyState();
}

class _FoodPageBodyState extends State<FoodPageBody> {
  PageController pageController = PageController(viewportFraction: 0.85);
  var _currentPageValue = 0.0;
  final double _scaleFactor = 0.8;

  bool get _isSearching => widget.searchQuery.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    pageController.addListener(() {
      setState(() {
        _currentPageValue = pageController.page!;
      });
    });
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  // Lọc list theo query
  List<ProductModel> _filter(List<ProductModel> list) {
    if (!_isSearching) return list;
    final q = widget.searchQuery.toLowerCase().trim();
    return list
        .where(
          (p) =>
              (p.name ?? '').toLowerCase().contains(q) ||
              (p.description ?? '').toLowerCase().contains(q),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    // ── Search mode ───────────────────────────────────────────
    if (_isSearching) {
      return _buildSearchResults();
    }

    // ── Normal mode ───────────────────────────────────────────
    return Column(
      children: [
        // Slider
        GetBuilder<PopularProductController>(
          builder: (ctrl) => ctrl.isLoaded
              ? SizedBox(
                  height: MediaQuery.of(context).size.height / 2.64,
                  child: PageView.builder(
                    controller: pageController,
                    itemCount: ctrl.popularProductList.length,
                    itemBuilder: (context, i) =>
                        _buildPageItem(i, ctrl.popularProductList[i]),
                  ),
                )
              : Center(
                  child: Padding(
                    padding: const EdgeInsets.all(40),
                    child: CircularProgressIndicator(
                      color: AppColors.mainColor,
                    ),
                  ),
                ),
        ),

        // Dots
        GetBuilder<PopularProductController>(
          builder: (ctrl) => DotsIndicator(
            dotsCount: ctrl.popularProductList.isEmpty
                ? 1
                : ctrl.popularProductList.length,
            position: _currentPageValue,
            decorator: DotsDecorator(
              activeColor: AppColors.mainColor,
              size: const Size.square(9.0),
              activeSize: const Size(18.0, 9.0),
              activeShape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5.0),
              ),
            ),
          ),
        ),

        SizedBox(height: Dimensions.height30(context)),

        // Section title
        Container(
          margin: EdgeInsets.only(
            left: Dimensions.width30(context),
            bottom: Dimensions.height10(context),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              BigText(text: "Các món ăn gợi ý"),
              SizedBox(width: Dimensions.width10(context)),
              Container(
                margin: const EdgeInsets.only(bottom: 3),
                child: BigText(text: ".", color: Colors.black26),
              ),
            ],
          ),
        ),

        // Recommended list
        GetBuilder<RecommendedProductController>(
          builder: (ctrl) => ctrl.isLoaded
              ? _buildRecommendedList(ctrl.recommendedProductList)
              : Center(
                  child: Padding(
                    padding: const EdgeInsets.all(40),
                    child: CircularProgressIndicator(
                      color: AppColors.mainColor,
                    ),
                  ),
                ),
        ),
      ],
    );
  }

  // ── Search results view ───────────────────────────────────────────────────
  Widget _buildSearchResults() {
    return GetBuilder<PopularProductController>(
      builder: (popCtrl) {
        return GetBuilder<RecommendedProductController>(
          builder: (recCtrl) {
            // Gộp cả 2 list, lọc và loại trùng theo id
            final allProducts = <ProductModel>[];
            final seenIds = <int>{};
            for (final p in [
              ...popCtrl.popularProductList,
              ...recCtrl.recommendedProductList,
            ]) {
              if (p.id != null && !seenIds.contains(p.id)) {
                seenIds.add(p.id!);
                allProducts.add(p);
              }
            }

            final results = _filter(allProducts);

            if (!popCtrl.isLoaded || !recCtrl.isLoaded) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(60),
                  child: CircularProgressIndicator(),
                ),
              );
            }

            if (results.isEmpty) {
              return _EmptySearch(query: widget.searchQuery);
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    Dimensions.width20(context),
                    16,
                    Dimensions.width20(context),
                    8,
                  ),
                  child: Text(
                    '${results.length} kết quả cho "${widget.searchQuery}"',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF6B7280),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                _buildRecommendedList(results),
              ],
            );
          },
        );
      },
    );
  }

  // ── Recommended / search result list ─────────────────────────────────────
  Widget _buildRecommendedList(List<ProductModel> list) {
    final fmt = NumberFormat('#,###', 'vi_VN');
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final product = list[index];
        return GestureDetector(
          onTap: () {
            // Tìm index gốc trong recommended list để navigate đúng
            final recCtrl = Get.find<RecommendedProductController>();
            final origIdx = recCtrl.recommendedProductList.indexWhere(
              (p) => p.id == product.id,
            );
            if (origIdx >= 0) {
              Get.toNamed(RouteHelper.getRecommendedFood(origIdx, "home"));
            } else {
              // Nếu là popular product
              final popCtrl = Get.find<PopularProductController>();
              final popIdx = popCtrl.popularProductList.indexWhere(
                (p) => p.id == product.id,
              );
              if (popIdx >= 0) {
                Get.toNamed(RouteHelper.getPopularFood(popIdx, "home"));
              }
            }
          },
          child: Container(
            margin: EdgeInsets.only(
              left: Dimensions.width20(context),
              right: Dimensions.width20(context),
              bottom: Dimensions.height10(context),
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(Dimensions.radius20(context)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                // Image
                ClipRRect(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(Dimensions.radius20(context)),
                    bottomLeft: Radius.circular(Dimensions.radius20(context)),
                  ),
                  child: Image.network(
                    AppConstants.BASE_URL + (product.img ?? ''),
                    width: Dimensions.listViewImgSize(context),
                    height: Dimensions.listViewImgSize(context),
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: Dimensions.listViewImgSize(context),
                      height: Dimensions.listViewImgSize(context),
                      color: const Color(0xFFFFF7ED),
                      child: Icon(
                        Icons.fastfood_rounded,
                        color: AppColors.mainColor,
                        size: 32,
                      ),
                    ),
                  ),
                ),

                // Info
                SizedBox(width: Dimensions.width10(context)),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: Dimensions.height10(context),
                      horizontal: 4,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Highlight tên nếu đang search
                        _isSearching
                            ? _HighlightText(
                                text: product.name ?? '',
                                query: widget.searchQuery,
                              )
                            : BigText(text: product.name ?? ''),

                        SizedBox(height: Dimensions.height10(context) / 2),

                        // Price
                        Text(
                          '${fmt.format(product.price ?? 0)}đ',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.mainColor,
                          ),
                        ),

                        SizedBox(height: Dimensions.height10(context) / 2),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconAndTextWidget(
                              icon: Icons.circle_sharp,
                              text: "Normal",
                              iconColor: AppColors.iconColor1,
                            ),
                            IconAndTextWidget(
                              icon: Icons.location_on,
                              text: product.location ?? "1.7km",
                              iconColor: AppColors.mainColor,
                            ),
                            IconAndTextWidget(
                              icon: Icons.access_time_rounded,
                              text: "32min",
                              iconColor: AppColors.iconColor2,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: Dimensions.width10(context)),
              ],
            ),
          ),
        );
      },
    );
  }

  // ── Page slider item (unchanged logic, cleaner code) ─────────────────────
  Widget _buildPageItem(int index, ProductModel product) {
    final screenHeight = MediaQuery.of(context).size.height;
    final pageViewContainer = screenHeight / 3.84;
    final height20 = screenHeight / 42.2;
    final radius30 = screenHeight / 28.13;

    Matrix4 matrix = Matrix4.identity();
    if (index == _currentPageValue.floor()) {
      var currScale = 1 - (_currentPageValue - index) * (1 - _scaleFactor);
      var currTrans = pageViewContainer * (1 - currScale) / 2;
      matrix = Matrix4.diagonal3Values(1, currScale, 1)
        ..setTranslationRaw(0, currTrans, 0);
    } else if (index == _currentPageValue.floor() + 1) {
      var currScale =
          _scaleFactor + (_currentPageValue - index + 1) * (1 - _scaleFactor);
      var currTrans = pageViewContainer * (1 - currScale) / 2;
      matrix = Matrix4.diagonal3Values(1, currScale, 1)
        ..setTranslationRaw(0, currTrans, 0);
    } else if (index == _currentPageValue.floor() - 1) {
      var currScale = 1 - (_currentPageValue - index) * (1 - _scaleFactor);
      var currTrans = pageViewContainer * (1 - currScale) / 2;
      matrix = Matrix4.diagonal3Values(1, currScale, 1)
        ..setTranslationRaw(0, currTrans, 0);
    } else {
      var currScale = 0.8;
      var currTrans = pageViewContainer * (1 - currScale) / 2;
      matrix = Matrix4.diagonal3Values(1, currScale, 1)
        ..setTranslationRaw(0, currTrans, 0);
    }

    return Transform(
      transform: matrix,
      child: Stack(
        children: [
          GestureDetector(
            onTap: () => Get.toNamed(RouteHelper.getPopularFood(index, "home")),
            child: Container(
              height: Dimensions.pageViewContainer(context),
              margin: EdgeInsets.only(
                left: Dimensions.width10(context),
                right: Dimensions.width10(context),
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(radius30),
                color: index.isEven
                    ? const Color(0xFF69c5df)
                    : const Color(0xFF9294cc),
                image: DecorationImage(
                  fit: BoxFit.cover,
                  image: NetworkImage(
                    AppConstants.BASE_URL + (product.img ?? ''),
                  ),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              margin: EdgeInsets.only(
                left: Dimensions.width30(context),
                right: Dimensions.width30(context),
                bottom: Dimensions.height30(context),
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(radius30),
                color: Colors.white,
                boxShadow: const [
                  BoxShadow(
                    color: Color(0xFFe8e8e8),
                    blurRadius: 5.0,
                    offset: Offset(0, 5),
                  ),
                  BoxShadow(color: Colors.white, offset: Offset(-5, 0)),
                  BoxShadow(color: Colors.white, offset: Offset(5, 0)),
                ],
              ),
              child: Container(
                padding: EdgeInsets.only(top: height20, left: 15, right: 15),
                child: AppColumn(text: product.name!),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Empty search state ────────────────────────────────────────────────────────
class _EmptySearch extends StatelessWidget {
  final String query;
  const _EmptySearch({required this.query});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: Center(
        child: Column(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7ED),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.search_off_rounded,
                size: 40,
                color: AppColors.mainColor,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Không tìm thấy "$query"',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1F2937),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Thử tìm với từ khóa khác nhé',
              style: TextStyle(fontSize: 13, color: Color(0xFF9CA3AF)),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Highlight matching text ───────────────────────────────────────────────────
class _HighlightText extends StatelessWidget {
  final String text;
  final String query;

  const _HighlightText({required this.text, required this.query});

  @override
  Widget build(BuildContext context) {
    if (query.isEmpty) return Text(text);

    final lowerText = text.toLowerCase();
    final lowerQuery = query.toLowerCase();
    final idx = lowerText.indexOf(lowerQuery);

    if (idx < 0) {
      return Text(
        text,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: Color(0xFF1F2937),
        ),
      );
    }

    return RichText(
      text: TextSpan(
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: Color(0xFF1F2937),
        ),
        children: [
          TextSpan(text: text.substring(0, idx)),
          TextSpan(
            text: text.substring(idx, idx + query.length),
            style: TextStyle(
              color: AppColors.mainColor,
              backgroundColor: AppColors.mainColor.withOpacity(0.12),
              fontWeight: FontWeight.w800,
            ),
          ),
          TextSpan(text: text.substring(idx + query.length)),
        ],
      ),
    );
  }
}
