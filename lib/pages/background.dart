import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remixicon/remixicon.dart';

import '/common/background.dart';
import '/common/io.dart';
import '/config.dart';
import '/data.dart';
import '/widget/bars.dart';
import '/widget/cards.dart';
import '/widget/icons.dart';

class BackgroundPage extends StatefulWidget {
  BackgroundPage({Key? key}) : super(key: key);

  @override
  State<BackgroundPage> createState() => _BackgroundPageState();
}

class _BackgroundPageState extends State<BackgroundPage> {
  bool _busy = false;

  Future<void> _pickImage() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 2400,
        imageQuality: 90,
      );
      if (picked == null) return;

      final path = await persistBackgroundImage(File(picked.path));
      if (path == null) {
        _showMessage("图片保存失败，请换一张试试");
        return;
      }

      AppData.backgroundImagePath = path;
      await writeConfig();
      if (!mounted) return;
      eventBus.fire(UpdateBackgroundState());
    } catch (e) {
      _showMessage("无法打开相册：$e");
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _removeImage() async {
    if (_busy) return;
    setState(() => _busy = true);
    final oldPath = AppData.backgroundImagePath;
    AppData.backgroundImagePath = "";
    await deleteBackgroundImage(oldPath);
    await writeConfig();
    if (!mounted) return;
    setState(() => _busy = false);
    eventBus.fire(UpdateBackgroundState());
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), duration: const Duration(seconds: 3)));
  }

  @override
  Widget build(BuildContext context) {
    final opacity = AppData.backgroundOpacity.clamp(0.0, 1.0).toDouble();
    return Scaffold(
      backgroundColor: readPageBackgroundColor(),
      body: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        slivers: [
          TopNavigationBar(
            "自定义背景",
            InkWell(
              child: Icon(Remix.close_line, size: 24, color: readTextColor()),
              onTap: () => Navigator.of(context).pop(),
            ),
            readBarBackgroundColor(),
            readTextColor(),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("预览", style: TextStyle(fontSize: 14, color: readTextColor2())),
                  const SizedBox(height: 8),
                  _PreviewCard(opacity: opacity),
                  const SizedBox(height: 16),
                  OptionsCard(
                    child: Column(
                      children: [
                        InkWell(
                          onTap: _busy ? null : _pickImage,
                          child: _item(
                            icon: Remix.image_add_line,
                            title: AppData.hasCustomBackground ? "更换背景图片" : "选择背景图片",
                            trailing: _busy
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : chevronRight(),
                          ),
                        ),
                        if (AppData.hasCustomBackground) ...[
                          Divider(height: 1, color: readLineColor()),
                          InkWell(
                            onTap: _busy ? null : _removeImage,
                            child: _item(
                              icon: Remix.delete_bin_line,
                              title: "移除背景",
                              trailing: chevronRight(),
                            ),
                          ),
                        ],
                        Divider(height: 1, color: readLineColor()),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text("不透明度", style: TextStyle(fontSize: 16, color: readTextColor())),
                              Text(
                                "${(opacity * 100).round()}%",
                                style: TextStyle(fontSize: 14, color: readColor()),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                          child: Slider(
                            value: opacity,
                            min: 0,
                            max: 1,
                            divisions: 20,
                            activeColor: readColor(),
                            inactiveColor: readLineColor(),
                            onChanged: AppData.hasCustomBackground
                                ? (value) {
                                    setState(() => AppData.backgroundOpacity = value);
                                  }
                                : null,
                            onChangeEnd: (value) async {
                              AppData.backgroundOpacity = value;
                              await writeConfig();
                              if (mounted) eventBus.fire(UpdateBackgroundState());
                            },
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              "不透明度越低，文字越清晰；建议 30%–60%。",
                              style: TextStyle(fontSize: 12, color: readTextColor2()),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _item({required IconData icon, required String title, required Widget trailing}) {
    return Row(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 0, 14),
          child: Icon(icon, color: readColor()),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 0, 14),
            child: Text(title, style: TextStyle(fontSize: 16, color: readTextColor())),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: trailing,
        ),
      ],
    );
  }
}

class _PreviewCard extends StatelessWidget {
  final double opacity;

  const _PreviewCard({Key? key, required this.opacity}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final hasImage = AppData.hasCustomBackground;
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: 280,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: readBackgroundColor()),
            if (hasImage)
              Opacity(
                opacity: opacity.clamp(0.0, 1.0).toDouble(),
                child: Image.file(
                  File(AppData.backgroundImagePath),
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                  errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
                ),
              )
            else
              DecoratedBox(
                decoration: BoxDecoration(gradient: readGradient()),
                child: const Center(
                  child: Icon(Remix.image_line, size: 56, color: Colors.white70),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "今天的课表",
                    style: TextStyle(fontSize: 13, color: readTextColor2()),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "还有 3 节~",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: readTextColor(),
                    ),
                  ),
                  const Spacer(),
                  _previewRow("1–2", "高等数学(A)", "A205J"),
                  const SizedBox(height: 6),
                  _previewRow("3–4", "大学英语", "3-201"),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _previewRow(String label, String name, String location) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: readCardBackgroundColor2().withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              gradient: readGradient(),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(label, style: const TextStyle(fontSize: 10, color: Colors.white)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13, color: readTextColor()),
            ),
          ),
          Text(location, style: TextStyle(fontSize: 11, color: readTextColor2())),
        ],
      ),
    );
  }
}
