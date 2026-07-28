import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:vimeo_player_flutter/vimeo_player_flutter.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';

class VimeoPlayerPlaceholder extends StatefulWidget {
  final String videoUrlOrId;
  final bool isMiniPlayer;
  final bool showOverlayPlayButtonInitially;

  const VimeoPlayerPlaceholder({
    super.key,
    required this.videoUrlOrId,
    this.isMiniPlayer = false,
    this.showOverlayPlayButtonInitially = true,
  });

  @override
  State<VimeoPlayerPlaceholder> createState() => _VimeoPlayerPlaceholderState();
}

class _VimeoPlayerPlaceholderState extends State<VimeoPlayerPlaceholder> {
  String _videoId = '';
  bool _showCustomPlayButton = true;
  bool _hasError = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _updateVideoState();
    _showCustomPlayButton = widget.showOverlayPlayButtonInitially && !_hasError;
  }

  @override
  void didUpdateWidget(VimeoPlayerPlaceholder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.videoUrlOrId != oldWidget.videoUrlOrId ||
        widget.showOverlayPlayButtonInitially !=
            oldWidget.showOverlayPlayButtonInitially) {
      _updateVideoState();
      bool newShowButtonState =
          widget.showOverlayPlayButtonInitially && !_hasError;
      if (newShowButtonState != _showCustomPlayButton) {
        setState(() {
          _showCustomPlayButton = newShowButtonState;
        });
      }
    }
  }

  void _updateVideoState() {
    String newVideoId = _extractVideoId(widget.videoUrlOrId);
    bool newHasError = false;
    String newErrorMessage = '';

    if (newVideoId == '0') {
      newHasError = true;
      newErrorMessage = "Invalid Vimeo Video Link";
    }

    if (newVideoId != _videoId ||
        newHasError != _hasError ||
        newErrorMessage != _errorMessage) {
      setState(() {
        _videoId = newVideoId;
        _hasError = newHasError;
        _errorMessage = newErrorMessage;
        if (_hasError) {
          _showCustomPlayButton = false;
        }
      });
    }
  }

  String _extractVideoId(String urlOrId) {
    if (urlOrId.contains('vimeo.com')) {
      Uri uri = Uri.parse(urlOrId);
      if (uri.pathSegments.isNotEmpty) {
        final lastSegment = uri.pathSegments.last;
        if (int.tryParse(lastSegment) != null) return lastSegment;
      }
    }
    if (int.tryParse(urlOrId) != null) return urlOrId;
    log("VimeoPlayerPlaceholder: Could not extract valid Video ID from '$urlOrId'");
    return '0';
  }

  void _handlePlayButtonPressed() {
    if (!_hasError) {
      setState(() {
        _showCustomPlayButton = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return _buildErrorPlaceholder(_errorMessage);
    }

    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: widget.isMiniPlayer
                  ? BorderRadius.circular(8)
                  : BorderRadius.zero,
            ),
            child: VimeoPlayer(
              key: ValueKey(_videoId),
              videoId: _videoId,
            ),
          ),
          if (_showCustomPlayButton)
            GestureDetector(
              onTap: _handlePlayButtonPressed,
              child: Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.4),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.play_arrow_rounded,
                  color: ColorName.primaryColor,
                  size: widget.isMiniPlayer ? 40 : 60,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildErrorPlaceholder(String message) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: widget.isMiniPlayer
              ? BorderRadius.circular(8)
              : BorderRadius.zero,
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                color: ColorName.primaryColor,
                size: widget.isMiniPlayer ? 30 : 50,
              ),
              const SizedBox(height: 8),
              TextWidget(
                text: message,
                color: Colors.white70,
                fontSize: widget.isMiniPlayer ? 10 : 12,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
