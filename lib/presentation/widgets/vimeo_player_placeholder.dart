// File: presentation/widgets/vimeo_player_placeholder.dart

import 'package:flutter/material.dart';
// This is the import for the actual package's VimeoPlayer
import 'package:vimeo_player_flutter/vimeo_player_flutter.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';

class VimeoPlayerPlaceholder extends StatefulWidget {
  final String videoUrlOrId;
  final bool isMiniPlayer;
  // initialAutoPlay is now effectively ignored by the package's player if it's always autoplay=0
  // We'll keep it to control the visibility of our custom button
  final bool showOverlayPlayButtonInitially;


  const VimeoPlayerPlaceholder({
    super.key,
    required this.videoUrlOrId,
    this.isMiniPlayer = false,
    this.showOverlayPlayButtonInitially = true, // Default to showing our button
  });

  @override
  State<VimeoPlayerPlaceholder> createState() => _VimeoPlayerPlaceholderState();
}

class _VimeoPlayerPlaceholderState extends State<VimeoPlayerPlaceholder> {
  String _videoId = '';
  bool _showCustomPlayButton = true; // Manages visibility of our overlay button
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
        widget.showOverlayPlayButtonInitially != oldWidget.showOverlayPlayButtonInitially) {
      _updateVideoState();
      // Only show custom button if requested AND no error
      bool newShowButtonState = widget.showOverlayPlayButtonInitially && !_hasError;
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

    // Check if state actually needs to change to avoid unnecessary rebuilds from here
    if (newVideoId != _videoId || newHasError != _hasError || newErrorMessage != _errorMessage) {
      setState(() {
        _videoId = newVideoId;
        _hasError = newHasError;
        _errorMessage = newErrorMessage;
        // If an error occurs, always hide the custom play button because the player won't work
        if (_hasError) {
          _showCustomPlayButton = false;
        }
      });
    }
  }


  String _extractVideoId(String urlOrId) {
    // ...(same extraction logic as before)...
    if (urlOrId.contains('vimeo.com')) {
      Uri uri = Uri.parse(urlOrId);
      if (uri.pathSegments.isNotEmpty) {
        final lastSegment = uri.pathSegments.last;
        if (int.tryParse(lastSegment) != null) return lastSegment;
      }
    }
    if (int.tryParse(urlOrId) != null) return urlOrId;
    print("VimeoPlayerPlaceholder: Could not extract valid Video ID from '$urlOrId'");
    return '0';
  }

  void _handlePlayButtonPressed() {
    // This button now only hides itself. The user will then click the Vimeo player's button.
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
              borderRadius: widget.isMiniPlayer ? BorderRadius.circular(8) : BorderRadius.zero,
            ),
            // The VimeoPlayer FROM THE PACKAGE vimeo_player_flutter
            // It does NOT have an `autoPlay` parameter.
            child: VimeoPlayer(
              key: ValueKey(_videoId), // Add a key to help Flutter rebuild if videoId changes
              videoId: _videoId,
            ),
          ),
          if (_showCustomPlayButton) // Only show if true and no error
            GestureDetector(
              onTap: _handlePlayButtonPressed,
              child: Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.4),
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
    // ...(same error placeholder as before)...
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: widget.isMiniPlayer ? BorderRadius.circular(8) : BorderRadius.zero,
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
