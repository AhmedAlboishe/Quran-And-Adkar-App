import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../size_config.dart';
import '../controllers/last_read_services.dart';
import '../quran_screen.dart';

class LastRead extends StatelessWidget {
  LastRead({super.key});
  final QuranController quranController = Get.find();

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        Get.to(() => QuranScreen());
        Future.delayed(const Duration(milliseconds: 10), () {
          quranController.quranLibraryCtrl
              .jumpToPage(quranController.lastPage.value - 1);
        });
      },
      child: Container(
        height: 150,
        padding: const EdgeInsets.all(8),
        margin: const EdgeInsets.symmetric(horizontal: 15),
        decoration: BoxDecoration(
          color: context.theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: context.theme.iconTheme.color!,
          ),
          boxShadow: [
            BoxShadow(
              color: Get.isDarkMode
                  ? const Color(0x2F646464)
                  : const Color(0x29000000),
              offset: const Offset(0, 2),
              blurRadius: 5,
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'أخــر قــــراءة',
              style: TextStyle(
                fontSize: getProportionateScreenWidth(15),
                fontWeight: FontWeight.w700,
              ),
            ),
            GetBuilder<QuranController>(
              id: 'last_read',
              builder: (quranCtrl) {
                // log('Last Read Page: ${quranCtrl.quranLibrary.currentPageNumber}');
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          quranController.quranLibrary
                              .getCurrentSurahDataByPageNumber(
                                  pageNumber:
                                      quranCtrl.quranLibraryCtrl.lastPage)
                              .arabicName,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: getProportionateScreenWidth(18),
                          ),
                        ),
                        Column(
                          children: [
                            const Icon(
                              Icons.bookmark_added_outlined,
                              size: 50,
                            ),
                            Text(
                              'صفحة ${quranCtrl.lastPage.value}',
                              style: TextStyle(
                                fontSize: getProportionateScreenWidth(15),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
