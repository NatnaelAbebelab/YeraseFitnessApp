import 'dart:developer';
import '../../config/router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:yerase/bloc/audiobooks/audiobook_bloc.dart';
import 'package:yerase/bloc/audiobooks/audiobook_event.dart';
import 'package:yerase/bloc/audiobooks/audiobook_state.dart';
import 'package:yerase/data/audiobook_model.dart';
import 'package:yerase/bloc/audiobooks/playlist_bloc.dart';
import 'package:yerase/data/playlist_model.dart' as AppPlaylist;
import 'package:yerase/core/utils/show_snackbar.dart' as app_snackbar;
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';
import 'package:yerase/utils/string_utils.dart';
import 'package:yerase/core/constants/url_constants.dart';
import 'package:yerase/presentation/widgets/background_image_widget.dart';

String _formatDurationForPlayer(Duration duration) {
  if (duration <= Duration.zero) return '0:00';
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  if (hours > 0) {
    return '$hours:$minutes:$seconds';
  }
  return '$minutes:$seconds';
}

class AudioPlayerScreen extends StatefulWidget {
  const AudioPlayerScreen({super.key});

  @override
  State<AudioPlayerScreen> createState() => _AudioPlayerScreenState();
}

class _AudioPlayerScreenState extends State<AudioPlayerScreen> {
  final ScrollController _timedTextScrollController = ScrollController();
  final TextEditingController _newPlaylistNameController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _timedTextScrollController.dispose();
    _newPlaylistNameController.dispose();
    super.dispose();
  }

  bool _canUserInteractWithPlaylistsBasedOnSourceType(
      BuildContext currentContext) {
    final audioState = BlocProvider.of<AudioBookBloc>(currentContext).state;
    if (audioState is AudioBookLoaded) {
      final isFullSource =
          audioState.activeAudioSourceType == AudioSourceType.full;
      log("[AudioPlayerScreen] Checking playlist permissions: isFullSource=$isFullSource");
      return isFullSource;
    }
    log("[AudioPlayerScreen] Checking playlist permissions: AudioBookState is not AudioBookLoaded.");
    return false;
  }

  void _handleMoreOptions(AudioBook audiobook) {
    final bool canInteractWithPlaylists =
        _canUserInteractWithPlaylistsBasedOnSourceType(context);

    showModalBottomSheet(
      context: context,
      backgroundColor: ColorName.darkColor.withValues(alpha: 0.97),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24.0),
          topRight: Radius.circular(24.0),
        ),
      ),
      builder: (moreOptionsContext) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 8.0, bottom: 0),
                  child: Container(
                    width: 40,
                    height: 5,
                    decoration: BoxDecoration(
                      color: ColorName.primaryColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
              if (canInteractWithPlaylists) ...[
                ListTile(
                  leading: const Icon(Icons.playlist_add_rounded,
                      color: ColorName.primaryColor),
                  title: const Text('Add to Playlist',
                      style: TextStyle(color: Colors.white)),
                  onTap: () {
                    Navigator.pop(moreOptionsContext);
                    _showAddToPlaylistModal(audiobook);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.playlist_play,
                      color: ColorName.primaryColor),
                  title: const Text('View My Playlists',
                      style: TextStyle(color: Colors.white)),
                  onTap: () {
                    Navigator.pop(moreOptionsContext);
                    context.pushNamed(RouteName.playlists);
                  },
                ),
              ] else ...[
                ListTile(
                  leading:
                      Icon(Icons.playlist_add_rounded, color: Colors.grey[700]),
                  title: Text('Add to Playlist',
                      style: TextStyle(color: Colors.grey[700])),
                  subtitle: Text(
                      'Available with a subscription that includes audiobooks access.',
                      style: TextStyle(color: Colors.grey[600], fontSize: 11)),
                  onTap: () {
                    Navigator.pop(moreOptionsContext);
                    app_snackbar.showSnackBar(
                      context,
                      "Playlist features are only available for the full audio version.",
                      isError: false,
                    );
                  },
                ),
                ListTile(
                  leading: Icon(Icons.playlist_play, color: Colors.grey[700]),
                  title: Text('View My Playlists',
                      style: TextStyle(color: Colors.grey[700])),
                  subtitle: Text(
                      'Available with a subscription that includes audiobooks access.',
                      style: TextStyle(color: Colors.grey[600], fontSize: 11)),
                  onTap: () {
                    Navigator.pop(moreOptionsContext);
                    app_snackbar.showSnackBar(
                      context,
                      "Playlist features are only available for the full audio version.",
                      isError: false,
                    );
                  },
                ),
              ],
              ListTile(
                leading: const Icon(Icons.favorite_border_rounded,
                    color: ColorName.primaryColor),
                title: const Text('Save to Favorites (Placeholder)',
                    style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(moreOptionsContext);
                  log("Save to Favorites tapped for ${audiobook.title}");
                  app_snackbar.showSnackBar(
                      context, 'Favorites (not yet implemented)',
                      isError: true);
                },
              ),
              ListTile(
                leading: const Icon(Icons.share_rounded,
                    color: ColorName.primaryColor),
                title: const Text('Share (Placeholder)',
                    style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(moreOptionsContext);
                  log("Share action tapped for ${audiobook.title}");
                  app_snackbar.showSnackBar(
                      context, 'Share (not yet implemented)',
                      isError: true);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAddToPlaylistModal(AudioBook audiobookToAdd) {
    _newPlaylistNameController.clear();
    final playlistBloc = BlocProvider.of<PlaylistBloc>(context);
    final currentState = playlistBloc.state;

    if (currentState is PlaylistInitial ||
        (currentState is PlaylistFailure &&
            !currentState.reason.toLowerCase().contains("loading")) ||
        (currentState is UserPlaylistsLoaded &&
            currentState.playlists.isEmpty &&
            !currentState.hasReachedMax)) {
      log("[AudioPlayerScreen] _showAddToPlaylistModal: Dispatching initial LoadUserPlaylists");
      playlistBloc.add(const LoadUserPlaylists(isInitialLoad: true));
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: ColorName.darkColor.withValues(alpha: 0.97),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24.0),
          topRight: Radius.circular(24.0),
        ),
      ),
      builder: (modalContext) {
        return BlocBuilder<PlaylistBloc, PlaylistState>(
          builder: (builderContext, playlistState) {
            return StatefulBuilder(
              builder: (BuildContext stfContext, StateSetter setModalState) {
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(stfContext).viewInsets.bottom,
                    left: 16,
                    right: 16,
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Center(
                          child: Padding(
                            padding:
                                const EdgeInsets.only(top: 8.0, bottom: 8.0),
                            child: Container(
                              width: 40,
                              height: 5,
                              decoration: BoxDecoration(
                                color: ColorName.primaryColor,
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 0, bottom: 16.0),
                          child: const TextWidget(
                            text: "Add to Playlist",
                            fontSize: 20,
                            weight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const TextWidget(
                          text: "Create a new playlist",
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _newPlaylistNameController,
                                autofocus: false,
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 16),
                                decoration: InputDecoration(
                                  hintText: "New playlist name...",
                                  hintStyle: TextStyle(
                                      color:
                                          Colors.white.withValues(alpha: 0.5),
                                      fontSize: 14),
                                  filled: true,
                                  fillColor:
                                      Colors.white.withValues(alpha: 0.08),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10.0),
                                    borderSide: BorderSide.none,
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10.0),
                                    borderSide: const BorderSide(
                                        color: ColorName.primaryColor,
                                        width: 1.5),
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 14.0, vertical: 12.0),
                                ),
                                cursorColor: ColorName.primaryColor,
                                onChanged: (text) {
                                  setModalState(() {});
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: ColorName.primaryColor,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 10),
                                minimumSize: const Size(70, 42),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10.0)),
                              ),
                              onPressed:
                                  _newPlaylistNameController.text.trim().isEmpty
                                      ? null
                                      : () {
                                          final playlistName =
                                              _newPlaylistNameController.text
                                                  .trim();
                                          BlocProvider.of<PlaylistBloc>(
                                                  builderContext)
                                              .add(
                                            CreateNewPlaylist(
                                              name: playlistName,
                                              audioIds: [audiobookToAdd.id],
                                            ),
                                          );
                                          Navigator.pop(modalContext);
                                        },
                              child: const TextWidget(
                                  text: "Create",
                                  color: ColorName.darkColor,
                                  weight: FontWeight.bold,
                                  fontSize: 14),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        const TextWidget(
                          text: "Or add to an existing playlist",
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                        const SizedBox(height: 12),
                        _buildExistingPlaylistsSection(
                            playlistState, modalContext, audiobookToAdd),
                        const SizedBox(height: 50),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildExistingPlaylistsSection(PlaylistState playlistState,
      BuildContext modalSheetContext, AudioBook audiobookToAdd) {
    if (playlistState is PlaylistLoading &&
        (playlistState.loadingMessage
                .toLowerCase()
                .contains("loading playlists") ||
            playlistState.loadingMessage
                .toLowerCase()
                .contains("refreshing playlists"))) {
      final bool playlistsAlreadyLoaded = BlocProvider.of<PlaylistBloc>(context)
              .state is UserPlaylistsLoaded &&
          (BlocProvider.of<PlaylistBloc>(context).state as UserPlaylistsLoaded)
              .playlists
              .isNotEmpty;
      if (!playlistsAlreadyLoaded) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 20.0),
            child: CircularProgressIndicator(color: ColorName.primaryColor),
          ),
        );
      }
    }

    if (playlistState is UserPlaylistsLoaded) {
      if (playlistState.playlists.isEmpty && playlistState.hasReachedMax) {
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 20.0),
          child: Center(
              child: TextWidget(
                  text: "No playlists available.",
                  color: Colors.white54,
                  fontSize: 13)),
        );
      }
      if (playlistState.playlists.isEmpty && !playlistState.hasReachedMax) {
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 20.0),
          child: Center(
              child: TextWidget(
                  text: "No playlists yet. Create one above!",
                  color: Colors.white54,
                  fontSize: 13)),
        );
      }

      bool showViewMoreCard = !playlistState.hasReachedMax;
      int itemCount =
          playlistState.playlists.length + (showViewMoreCard ? 1 : 0);
      bool isLoadingMore =
          (BlocProvider.of<PlaylistBloc>(context).state is PlaylistLoading &&
              (BlocProvider.of<PlaylistBloc>(context).state as PlaylistLoading)
                  .loadingMessage
                  .toLowerCase()
                  .contains("more"));

      return SizedBox(
        height: 190,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: itemCount,
          itemBuilder: (ctx, index) {
            if (index == playlistState.playlists.length && showViewMoreCard) {
              return _buildViewMoreCard(context, isLoadingMore);
            }
            final playlist = playlistState.playlists[index];
            return _buildPlaylistCard(
                modalSheetContext, playlist, audiobookToAdd);
          },
        ),
      );
    } else if (playlistState is PlaylistFailure) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 20.0),
        child: Center(
            child: TextWidget(
                text: "Error: ${playlistState.reason}",
                color: Colors.redAccent,
                fontSize: 13,
                textAlign: TextAlign.center)),
      );
    }

    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 20.0),
      child: Center(
          child: TextWidget(
              text: "Fetching playlists...",
              color: Colors.white54,
              fontSize: 13)),
    );
  }

  Widget _buildViewMoreCard(BuildContext parentContext, bool isLoadingMore) {
    return GestureDetector(
      onTap: isLoadingMore
          ? null
          : () {
              log("[AudioPlayerScreen] 'View More' card tapped. Dispatching LoadMoreUserPlaylists.");
              BlocProvider.of<PlaylistBloc>(parentContext)
                  .add(const LoadMoreUserPlaylists());
            },
      child: Container(
        width: 140,
        margin: const EdgeInsets.only(right: 12.0),
        decoration: BoxDecoration(
          color: Colors.grey[800]?.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(12.0),
          border: Border.all(
              color: ColorName.primaryColor.withValues(alpha: 0.5), width: 1),
        ),
        child: Center(
          child: isLoadingMore
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                      strokeWidth: 2.5, color: ColorName.primaryColor),
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.add_circle_outline_rounded,
                        color: ColorName.primaryColor, size: 36),
                    const SizedBox(height: 8),
                    const TextWidget(
                      text: "View More",
                      color: ColorName.primaryColor,
                      fontSize: 14,
                      weight: FontWeight.w600,
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildPlaylistCard(BuildContext modalSheetContext,
      AppPlaylist.Playlist playlist, AudioBook audiobookToAdd) {
    String? displayThumbnailUrl;
    if (playlist.audios.isNotEmpty &&
        playlist.audios.last.thumbnail.isNotEmpty) {
      final lastAudioThumbnail = playlist.audios.last.thumbnail;
      displayThumbnailUrl = lastAudioThumbnail.startsWith('http')
          ? lastAudioThumbnail
          : '$getAudiobookThumbnailUrl$lastAudioThumbnail';
    }

    return GestureDetector(
      onTap: () {
        log("[AudioPlayerScreen] Tapped on playlist card: ${playlist.name}. Dispatching AddAudioToExistingPlaylist.");
        List<String> currentAudioIds =
            playlist.audios.map((audio) => audio.id).toList();
        BlocProvider.of<PlaylistBloc>(context).add(
          AddAudioToExistingPlaylist(
            playlistId: playlist.id,
            audioIdToAdd: audiobookToAdd.id,
            currentPlaylistName: playlist.name,
            currentAudioIdsInPlaylist: currentAudioIds,
          ),
        );
        Navigator.pop(modalSheetContext);
      },
      child: Container(
        width: 140,
        margin: const EdgeInsets.only(right: 12.0),
        decoration: BoxDecoration(
            color: Colors.grey[850]?.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(12.0),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 4,
                  offset: const Offset(0, 2)),
            ]),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12.0),
                  topRight: Radius.circular(12.0),
                ),
                child: displayThumbnailUrl != null
                    ? CachedNetworkImage(
                        imageUrl: displayThumbnailUrl,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        placeholder: (context, url) =>
                            Container(color: Colors.grey[800]),
                        errorWidget: (context, url, error) => Container(
                          width: double.infinity,
                          color: Colors.grey[700],
                          child: const Center(
                              child: Icon(
                                  Icons.photo_size_select_actual_outlined,
                                  color: Colors.white30,
                                  size: 40)),
                        ),
                      )
                    : Container(
                        width: double.infinity,
                        color: Colors.grey[700],
                        child: const Center(
                            child: Icon(Icons.queue_music_rounded,
                                color: Colors.white30, size: 40)),
                      ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(10.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    TextWidget(
                      text: capitalizeWords(playlist.name),
                      color: Colors.white,
                      fontSize: 14,
                      weight: FontWeight.w600,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    TextWidget(
                      text:
                          "${playlist.audios.length} ${playlist.audios.length == 1 ? 'audiobook' : 'audiobooks'}",
                      color: Colors.white70,
                      fontSize: 11,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return BlocListener<PlaylistBloc, PlaylistState>(
      listener: (context, state) {
        if (state is PlaylistOperationSuccess) {
          String message = state.successMessage;
          if (state.successMessage
              .toLowerCase()
              .contains("created successfully")) {
            message = "Playlist is created and audio is added successfully!";
            app_snackbar.showSnackBar(context, message, isError: false);
          } else if (state.successMessage
              .toLowerCase()
              .contains("audio added")) {
            message = "Audio is added to playlist successfully!";
            app_snackbar.showSnackBar(context, message, isError: false);
          } else if (state.successMessage
              .toLowerCase()
              .contains("removed successfully")) {
            message = "Audio is removed from playlist successfully!";
            app_snackbar.showSnackBar(context, message, isError: false);
          } else if (state.successMessage
              .toLowerCase()
              .contains("deleted successfully")) {
            message = "Playlist is deleted successfully!";
            app_snackbar.showSnackBar(context, message, isError: false);
          }
        } else if (state is PlaylistDeletionSuccess) {
          app_snackbar.showSnackBar(context, state.successMessage,
              isError: false);
        } else if (state is PlaylistFailure) {
          app_snackbar.showSnackBar(context, state.reason, isError: true);
        }
      },
      child: BlocBuilder<AudioBookBloc, AudioBookState>(
        builder: (context, audioState) {
          if (audioState is! AudioBookLoaded ||
              audioState.activeAudiobookObject == null) {
            return Scaffold(
              extendBodyBehindAppBar: true,
              appBar: AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                iconTheme: const IconThemeData(color: Colors.white),
              ),
              body: const Stack(
                children: [
                  BackgroundImageWidget(),
                  Center(
                    child: TextWidget(
                      text: "No active audiobook.",
                      color: Colors.white70,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            );
          }

          final audiobook = audioState.activeAudiobookObject!;
          final String thumbnailUrl = audiobook.thumbnail.startsWith('http')
              ? audiobook.thumbnail
              : '$getAudiobookThumbnailUrl${audiobook.thumbnail}';

          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            if (audioState.currentHighlightedSegmentIndex != null &&
                audioState.currentTimedText.isNotEmpty &&
                _timedTextScrollController.hasClients &&
                _timedTextScrollController.position.hasContentDimensions) {
              double itemExtent = 28.0;
              double visibleContainerHeight = 100.0;
              double targetOffset =
                  (audioState.currentHighlightedSegmentIndex! * itemExtent) -
                      (visibleContainerHeight / 2) +
                      (itemExtent / 2);
              targetOffset = targetOffset.clamp(
                  _timedTextScrollController.position.minScrollExtent,
                  _timedTextScrollController.position.maxScrollExtent);
              _timedTextScrollController.animateTo(
                targetOffset,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              );
            }
          });

          return Scaffold(
            extendBodyBehindAppBar: true,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              iconTheme: const IconThemeData(color: Colors.white),
              title: TextWidget(
                text: capitalizeWords(audiobook.title),
                color: Colors.white.withValues(alpha: 0.8),
                fontSize: 16,
                weight: FontWeight.w500,
              ),
              centerTitle: true,
              actions: [
                IconButton(
                  icon: const Icon(Icons.more_vert_rounded),
                  tooltip: "More options",
                  onPressed: () {
                    _handleMoreOptions(audiobook);
                  },
                ),
              ],
            ),
            body: Stack(
              children: [
                const BackgroundImageWidget(opacity: 0.5),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24.0).copyWith(
                    top: kToolbarHeight +
                        MediaQuery.of(context).padding.top +
                        20,
                    bottom: 20,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        flex: 5,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12.0),
                              child: CachedNetworkImage(
                                imageUrl: thumbnailUrl,
                                width: screenWidth * 0.75,
                                height: screenWidth * 0.75,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => Container(
                                  width: screenWidth * 0.75,
                                  height: screenWidth * 0.75,
                                  color: Colors.grey[850],
                                  child: const Center(
                                      child: CircularProgressIndicator(
                                    color: ColorName.primaryColor,
                                    strokeWidth: 2,
                                  )),
                                ),
                                errorWidget: (context, url, error) => Container(
                                  width: screenWidth * 0.75,
                                  height: screenWidth * 0.75,
                                  color: Colors.grey[800],
                                  child: const Icon(Icons.broken_image_rounded,
                                      color: Colors.white30, size: 60),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            TextWidget(
                              text: capitalizeWords(audiobook.title),
                              color: Colors.white,
                              fontSize: 22,
                              weight: FontWeight.bold,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 6),
                            TextWidget(
                              text:
                                  "By ${capitalizeWords(audiobook.category.name)}",
                              color: Colors.white.withValues(alpha: 0.7),
                              fontSize: 15,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 20),
                            if (audioState.currentTimedText.isNotEmpty &&
                                (audioState.playbackStatus ==
                                        PlaybackUiStatus.playing ||
                                    audioState.playbackStatus ==
                                        PlaybackUiStatus.paused))
                              Container(
                                height: 100,
                                padding: const EdgeInsets.symmetric(
                                    vertical: 8, horizontal: 8),
                                decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(8)),
                                child: Scrollbar(
                                  controller: _timedTextScrollController,
                                  thumbVisibility: false,
                                  child: ListView.builder(
                                    controller: _timedTextScrollController,
                                    itemCount:
                                        audioState.currentTimedText.length,
                                    itemBuilder: (context, index) {
                                      final segment =
                                          audioState.currentTimedText[index];
                                      final isHighlighted = index ==
                                          audioState
                                              .currentHighlightedSegmentIndex;
                                      return Padding(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 2.0),
                                        child: TextWidget(
                                          text: segment.text,
                                          color: isHighlighted
                                              ? ColorName.primaryColor
                                              : Colors.white
                                                  .withValues(alpha: 0.7),
                                          fontSize: isHighlighted ? 17 : 16,
                                          weight: isHighlighted
                                              ? FontWeight.w600
                                              : FontWeight.normal,
                                          textAlign: TextAlign.center,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              )
                            else if (audioState.activeAudiobookObject != null &&
                                audioState.currentTimedText.isEmpty &&
                                (audioState.playbackStatus ==
                                        PlaybackUiStatus.playing ||
                                    audioState.playbackStatus ==
                                        PlaybackUiStatus.paused))
                              Padding(
                                padding: const EdgeInsets.only(
                                    top: 8.0, bottom: 4.0),
                                child: TextWidget(
                                  text: "Synced text not available.",
                                  color: Colors.white.withValues(alpha: 0.5),
                                  fontSize: 14,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                          ],
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (audioState.totalDuration > Duration.zero)
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10.0),
                                child: Column(
                                  children: [
                                    SliderTheme(
                                      data: SliderTheme.of(context).copyWith(
                                        activeTrackColor:
                                            ColorName.primaryColor,
                                        inactiveTrackColor: Colors.grey[700],
                                        thumbColor: ColorName.primaryColor,
                                        overlayColor: ColorName.primaryColor
                                            .withAlpha(60),
                                        thumbShape: const RoundSliderThumbShape(
                                            enabledThumbRadius: 7.0),
                                        overlayShape:
                                            const RoundSliderOverlayShape(
                                                overlayRadius: 18.0),
                                        trackHeight: 3.0,
                                      ),
                                      child: Slider(
                                        value: audioState
                                            .currentPosition.inMilliseconds
                                            .toDouble()
                                            .clamp(
                                                0.0,
                                                audioState.totalDuration
                                                    .inMilliseconds
                                                    .toDouble()),
                                        min: 0.0,
                                        max: audioState
                                            .totalDuration.inMilliseconds
                                            .toDouble(),
                                        onChanged: (value) {
                                          context.read<AudioBookBloc>().add(
                                              SeekAudio(Duration(
                                                  milliseconds:
                                                      value.toInt())));
                                        },
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16.0),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          TextWidget(
                                              text: _formatDurationForPlayer(
                                                  audioState.currentPosition),
                                              color: Colors.white70,
                                              fontSize: 12),
                                          TextWidget(
                                              text: _formatDurationForPlayer(
                                                  audioState.totalDuration),
                                              color: Colors.white70,
                                              fontSize: 12),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 15.0),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.replay_10_rounded,
                                        color: Colors.white70, size: 28),
                                    onPressed: () {
                                      final newPosition =
                                          audioState.currentPosition -
                                              const Duration(seconds: 10);
                                      context.read<AudioBookBloc>().add(
                                          SeekAudio(newPosition < Duration.zero
                                              ? Duration.zero
                                              : newPosition));
                                    },
                                  ),
                                  Container(
                                    decoration: BoxDecoration(
                                        color: ColorName.primaryColor,
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: ColorName.primaryColor
                                                .withValues(alpha: 0.5),
                                            blurRadius: 10,
                                            spreadRadius: 2,
                                          )
                                        ]),
                                    child: IconButton(
                                      padding: EdgeInsets.zero,
                                      icon: Icon(
                                        audioState.playbackStatus ==
                                                PlaybackUiStatus.playing
                                            ? Icons.pause_rounded
                                            : (audioState.playbackStatus ==
                                                    PlaybackUiStatus.completed
                                                ? Icons.replay_rounded
                                                : Icons.play_arrow_rounded),
                                        color: ColorName.darkColor,
                                        size: 48,
                                      ),
                                      onPressed: () {
                                        context
                                            .read<AudioBookBloc>()
                                            .add(TogglePlayPause(
                                              audioBookId: audiobook.id,
                                              audiobook: audiobook,
                                              sourceType: audioState
                                                  .activeAudioSourceType,
                                            ));
                                      },
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.forward_30_rounded,
                                        color: Colors.white70, size: 28),
                                    onPressed: () {
                                      final newPosition =
                                          audioState.currentPosition +
                                              const Duration(seconds: 30);
                                      context.read<AudioBookBloc>().add(
                                          SeekAudio(newPosition >
                                                  audioState.totalDuration
                                              ? audioState.totalDuration
                                              : newPosition));
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
