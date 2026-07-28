import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:yerase/core/constants/url_constants.dart';
import 'package:yerase/data/playlist_model.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/utils/string_utils.dart';
import '../../bloc/audiobooks/audiobook_bloc.dart';
import '../../bloc/audiobooks/audiobook_event.dart';
import '../../bloc/audiobooks/audiobook_state.dart';
import '../../bloc/audiobooks/playlist_bloc.dart';
import '../../data/audiobook_model.dart';
import '../widgets/background_image_widget.dart';
import '../widgets/text_widget.dart';
import 'package:yerase/core/utils/show_snackbar.dart' as app_snackbar;
import 'package:yerase/presentation/widgets/confirmation_dialog_bottom_sheet.dart';
import '../../config/router.dart';
import 'dart:developer';

String _formatAudioDurationScreen(Duration duration) {
  if (duration <= Duration.zero) return '0:00';
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  if (hours > 0) {
    return '$hours:$minutes:$seconds';
  }
  return '$minutes:$seconds';
}

class AudioListItem extends StatelessWidget {
  final PlaylistAudioItem audioItem;
  final String playlistId;

  const AudioListItem({
    super.key,
    required this.audioItem,
    required this.playlistId,
  });

  @override
  Widget build(BuildContext context) {
    const EdgeInsets itemMargin = EdgeInsets.symmetric(vertical: 6.0);
    final BorderRadius itemBorderRadius = BorderRadius.circular(8.0);

    final String fullAudioUrl = audioItem.audio.startsWith('http')
        ? audioItem.audio
        : '$getAudiobookFullAudio${audioItem.audio}';
    final String fullThumbnailUrl = audioItem.thumbnail.startsWith('http')
        ? audioItem.thumbnail
        : '$getAudiobookThumbnailUrl${audioItem.thumbnail}';

    final AudioBook audiobookForPlayer = AudioBook(
      id: audioItem.id,
      title: audioItem.title,
      category:
          Category(id: 'default_playlist_category_id', name: 'From Playlist'),
      overview: 'Audio from playlist "${capitalizeWords(audioItem.title)}".',
      description:
          'Playing "${capitalizeWords(audioItem.title)}". More details might be available in the main library.',
      audio: fullAudioUrl,
      slicedAudio: '',
      duration: audioItem.duration,
      thumbnail: fullThumbnailUrl,
      isDeleted: false,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      recordTime: DateTime.now(),
    );

    return Dismissible(
      key: Key("playlist_audio_${audioItem.id}_$playlistId"),
      direction: DismissDirection.endToStart,
      confirmDismiss: (direction) async {
        bool? didConfirm;
        await showReusableConfirmationBottomSheet(
          context: context,
          iconData: Icons.delete_outline_rounded,
          iconColor: Colors.redAccent,
          title: 'Remove Audio',
          description:
              'Are you sure you want to remove "${capitalizeWords(audioItem.title)}" from this playlist?',
          actions: [
            BottomSheetAction(
                text: 'CANCEL',
                onPressed: () => didConfirm = false,
                isPrimary: false),
            BottomSheetAction(
                text: 'REMOVE',
                onPressed: () => didConfirm = true,
                isPrimary: true),
          ],
        );
        return didConfirm ?? false;
      },
      onDismissed: (direction) {
        context.read<PlaylistBloc>().add(
              RemoveAudioFromExistingPlaylist(
                  playlistId: playlistId, audioIdToRemove: audioItem.id),
            );
      },
      background: Container(
        margin: itemMargin,
        decoration: BoxDecoration(
            color: Colors.redAccent.withValues(alpha: 0.85),
            borderRadius: itemBorderRadius),
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        alignment: Alignment.centerRight,
        child: const Icon(Icons.delete_sweep_rounded,
            color: Colors.white, size: 28),
      ),
      child: Card(
        margin: itemMargin,
        shape: RoundedRectangleBorder(borderRadius: itemBorderRadius),
        color: ColorName.darkColor.withValues(alpha: 0.45),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: itemBorderRadius,
          onTap: () {
            log('Playing from playlist: ${capitalizeWords(audiobookForPlayer.title)} (ID: ${audiobookForPlayer.id})');
            log('Audio URL for player: ${audiobookForPlayer.audio}');

            if (audiobookForPlayer.audio.isEmpty ||
                !audiobookForPlayer.audio.startsWith('http')) {
              app_snackbar.showSnackBar(context,
                  'Full audio URL is not correctly formed or is missing.',
                  isError: true);
              return;
            }
            context.read<AudioBookBloc>().add(
                  TogglePlayPause(
                    audioBookId: audiobookForPlayer.id,
                    audiobook: audiobookForPlayer,
                    sourceType: AudioSourceType.full,
                  ),
                );
            context.pushNamed(RouteName.audioPlayer);
          },
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(Icons.audiotrack,
                    color: Theme.of(context).primaryColor, size: 40),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextWidget(
                          text: capitalizeWords(audioItem.title),
                          weight: FontWeight.w600,
                          color: Colors.white.withValues(alpha: 0.95),
                          fontSize: 16,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 5),
                      TextWidget(
                          text:
                              'Duration: ${audioItem.duration ~/ 60}:${(audioItem.duration % 60).toString().padLeft(2, '0')}',
                          color: Colors.white.withValues(alpha: 0.7),
                          fontSize: 13),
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
}

class PlaylistDetailsScreen extends StatefulWidget {
  final String playlistId;
  final String? initialPlaylistName;

  const PlaylistDetailsScreen({
    super.key,
    required this.playlistId,
    this.initialPlaylistName,
  });

  static Route<void> route(
      {required String playlistId, String? initialPlaylistName}) {
    return MaterialPageRoute(
      builder: (_) => BlocProvider.value(
        value: BlocProvider.of<PlaylistBloc>(_),
        child: PlaylistDetailsScreen(
          playlistId: playlistId,
          initialPlaylistName: initialPlaylistName,
        ),
      ),
    );
  }

  @override
  State<PlaylistDetailsScreen> createState() => _PlaylistDetailsScreenState();
}

class _PlaylistDetailsScreenState extends State<PlaylistDetailsScreen> {
  final ScrollController _timedTextScrollControllerMini = ScrollController();

  @override
  void initState() {
    super.initState();
    context.read<PlaylistBloc>().add(LoadPlaylistDetails(widget.playlistId));
  }

  @override
  void dispose() {
    _timedTextScrollControllerMini.dispose();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    context.read<PlaylistBloc>().add(LoadPlaylistDetails(widget.playlistId));
  }

  Widget _buildNowPlayingBar(BuildContext context, AudioBookLoaded audioState) {
    final audiobook = audioState.activeAudiobookObject!;
    final String thumbnailUrl = audiobook.thumbnail.startsWith('http')
        ? audiobook.thumbnail
        : '$getAudiobookThumbnailUrl${audiobook.thumbnail}';

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (audioState.currentHighlightedSegmentIndex != null &&
          audioState.currentTimedText.isNotEmpty &&
          audioState.currentHighlightedSegmentIndex! <
              audioState.currentTimedText.length &&
          _timedTextScrollControllerMini.hasClients &&
          _timedTextScrollControllerMini.position.hasContentDimensions) {
        double itemExtent = 22.0;
        double containerHeight = 50.0;
        double targetOffset =
            (audioState.currentHighlightedSegmentIndex! * itemExtent) -
                (containerHeight / 2) +
                (itemExtent / 2);
        targetOffset = targetOffset.clamp(
            _timedTextScrollControllerMini.position.minScrollExtent,
            _timedTextScrollControllerMini.position.maxScrollExtent);
        _timedTextScrollControllerMini.animateTo(
          targetOffset,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    });

    return GestureDetector(
      onTap: () {
        log("[PlaylistDetailsScreen][NowPlayingBar] Tapped. Navigating to AudioPlayerScreen for ${audiobook.id}",
            name: "PlaylistDetailsScreen");
        context.pushNamed(RouteName.audioPlayer);
      },
      child: Material(
        color: ColorName.darkColor.withAlpha(250),
        elevation: 16,
        shadowColor: Colors.black.withValues(alpha: 0.6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            border: Border(
                top: BorderSide(
                    color: ColorName.primaryColor.withValues(alpha: 0.4),
                    width: 1.0)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 50,
                    height: 50,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: CachedNetworkImage(
                        imageUrl: thumbnailUrl,
                        fit: BoxFit.cover,
                        placeholder: (context, url) =>
                            Container(color: Colors.grey[800]),
                        errorWidget: (context, url, error) => Container(
                            color: Colors.grey[700],
                            child: const Icon(Icons.music_note_rounded,
                                color: Colors.white30, size: 24)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TextWidget(
                            text: capitalizeWords(audiobook.title),
                            color: Colors.white,
                            fontSize: 16,
                            weight: FontWeight.w600,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 2),
                        if (audioState.playbackStatus ==
                            PlaybackUiStatus.loading)
                          const TextWidget(
                              text: "Loading...",
                              color: Colors.white70,
                              fontSize: 13)
                        else if (audioState.playbackStatus ==
                                PlaybackUiStatus.error &&
                            audioState.playbackError != null)
                          TextWidget(
                              text: "Error: ${audioState.playbackError}",
                              color: Colors.orangeAccent.shade200,
                              fontSize: 13,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis)
                        else
                          TextWidget(
                              text: capitalizeWords(
                                  audiobook.category.name.isNotEmpty
                                      ? audiobook.category.name
                                      : "Audiobook"),
                              color: Colors.white.withValues(alpha: 0.65),
                              fontSize: 13),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (audioState.playbackStatus == PlaybackUiStatus.loading)
                    SizedBox(
                        width: 40,
                        height: 40,
                        child: Center(
                            child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: ColorName.primaryColor)))
                  else
                    IconButton(
                      padding: EdgeInsets.zero,
                      constraints:
                          const BoxConstraints(minWidth: 40, minHeight: 40),
                      icon: Icon(
                        audioState.playbackStatus == PlaybackUiStatus.playing
                            ? Icons.pause_circle_filled_rounded
                            : (audioState.playbackStatus ==
                                    PlaybackUiStatus.completed
                                ? Icons.replay_circle_filled_rounded
                                : Icons.play_circle_fill_rounded),
                        color: ColorName.primaryColor,
                        size: 40,
                      ),
                      onPressed: () {
                        context.read<AudioBookBloc>().add(TogglePlayPause(
                              audioBookId: audiobook.id,
                              audiobook: audiobook,
                              sourceType: audioState.activeAudioSourceType,
                            ));
                      },
                    ),
                ],
              ),
              if (audioState.playbackStatus != PlaybackUiStatus.loading &&
                  audioState.playbackStatus != PlaybackUiStatus.initial &&
                  audioState.totalDuration >
                      Duration.zero) ...[
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 0.0),
                  child: Column(
                    children: [
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          activeTrackColor: ColorName.primaryColor,
                          inactiveTrackColor: Colors.grey[800],
                          thumbColor: ColorName.primaryColor,
                          overlayColor: ColorName.primaryColor.withAlpha(60),
                          thumbShape: const RoundSliderThumbShape(
                              enabledThumbRadius: 6.0, elevation: 1.0),
                          overlayShape: const RoundSliderOverlayShape(
                              overlayRadius: 14.0),
                          trackHeight: 2.5,
                          trackShape: const RoundedRectSliderTrackShape(),
                          showValueIndicator: ShowValueIndicator.never,
                        ),
                        child: Slider(
                          value: audioState.currentPosition
                              .inMilliseconds
                              .toDouble()
                              .clamp(
                                  0.0,
                                  audioState.totalDuration
                                              .inMilliseconds >
                                          0
                                      ? audioState.totalDuration
                                          .inMilliseconds
                                          .toDouble()
                                      : 0.0),
                          min: 0.0,
                          max: audioState.totalDuration
                                      .inMilliseconds >
                                  0
                              ? audioState.totalDuration
                                  .inMilliseconds
                                  .toDouble()
                              : 1.0,
                          onChanged: (audioState.playbackStatus ==
                                      PlaybackUiStatus.playing ||
                                  audioState.playbackStatus ==
                                      PlaybackUiStatus.paused ||
                                  audioState.playbackStatus ==
                                      PlaybackUiStatus.completed)
                              ? (value) => context.read<AudioBookBloc>().add(
                                  SeekAudio(
                                      Duration(milliseconds: value.toInt())))
                              : null,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(
                            left: 8.0, right: 8.0, bottom: 2.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            TextWidget(
                                text: _formatAudioDurationScreen(
                                    audioState.currentPosition),
                                color: Colors.white.withValues(alpha: 0.6),
                                fontSize: 11),
                            TextWidget(
                                text: _formatAudioDurationScreen(
                                    audioState.totalDuration),
                                color: Colors.white.withValues(alpha: 0.6),
                                fontSize: 11),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (audioState.currentTimedText.isNotEmpty &&
                  (audioState.playbackStatus == PlaybackUiStatus.playing ||
                      audioState.playbackStatus ==
                          PlaybackUiStatus.paused)) ...[
                const SizedBox(height: 8),
                Container(
                  constraints: const BoxConstraints(maxHeight: 50),
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                  decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(6)),
                  child: Scrollbar(
                    controller: _timedTextScrollControllerMini,
                    thumbVisibility: false,
                    thickness: 2.0,
                    radius: const Radius.circular(2.0),
                    child: ListView.builder(
                      controller: _timedTextScrollControllerMini,
                      padding: EdgeInsets.zero,
                      itemCount: audioState.currentTimedText.length,
                      itemBuilder: (context, index) {
                        final segment = audioState.currentTimedText[index];
                        final isHighlighted =
                            index == audioState.currentHighlightedSegmentIndex;
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 1.5),
                          child: TextWidget(
                            text: segment.text,
                            color: isHighlighted
                                ? ColorName.primaryColor.withValues(alpha: 0.95)
                                : Colors.white.withValues(alpha: 0.65),
                            fontSize: isHighlighted ? 14 : 13.5,
                            weight: isHighlighted
                                ? FontWeight.w600
                                : FontWeight.normal,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ] else if (audioState.activeAudiobookObject != null &&
                  audioState.currentTimedText.isEmpty &&
                  (audioState.playbackStatus == PlaybackUiStatus.playing ||
                      audioState.playbackStatus == PlaybackUiStatus.paused))
                Padding(
                  padding: const EdgeInsets.only(top: 8.0, bottom: 4.0),
                  child: TextWidget(
                      text: "Synced text not available.",
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: 12,
                      textAlign: TextAlign.center),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentPlaylistName = context.select((PlaylistBloc bloc) {
      final state = bloc.state;
      if (state is PlaylistOperationSuccess &&
          state.playlist.id == widget.playlistId) {
        return state.playlist.name;
      }
      return widget.initialPlaylistName ?? 'Playlist';
    });

    return Scaffold(
      appBar: AppBar(
        title: TextWidget(
            text: capitalizeWords(currentPlaylistName),
            color: Colors.white,
            fontSize: 20,
            weight: FontWeight.bold),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back to Library',
          onPressed: () {
            context.goNamed(RouteName.audioBooks);
          },
        ),
        backgroundColor: ColorName.darkColor.withValues(alpha: 0.85),
        elevation: 2,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: BlocBuilder<AudioBookBloc, AudioBookState>(
        builder: (context, audioState) {
          final isNowPlayingBarVisible = audioState is AudioBookLoaded &&
              audioState.activeAudiobookObject != null &&
              audioState.playbackStatus != PlaybackUiStatus.initial &&
              audioState.playbackStatus != PlaybackUiStatus.stopped;

          return Column(
            children: [
              Expanded(
                child: Stack(
                  children: [
                    const BackgroundImageWidget(),
                    BlocConsumer<PlaylistBloc, PlaylistState>(
                      listener: (context, playlistState) {
                        if (playlistState is PlaylistFailure) {
                          app_snackbar.showSnackBar(
                              context, 'Error: ${playlistState.reason}',
                              isError: true);
                        } else if (playlistState is PlaylistOperationSuccess &&
                            playlistState.successMessage.isNotEmpty) {
                          if (playlistState.successMessage
                                  .toLowerCase()
                                  .contains("removed") ||
                              playlistState.successMessage
                                  .toLowerCase()
                                  .contains("deleted")) {
                            app_snackbar.showSnackBar(
                                context, playlistState.successMessage,
                                isError: false);
                            context
                                .read<PlaylistBloc>()
                                .add(LoadPlaylistDetails(widget.playlistId));
                          }
                        }
                      },
                      builder: (context, playlistState) {
                        if (playlistState is PlaylistLoading &&
                            (playlistState.loadingMessage
                                    .contains('playlist details') ||
                                playlistState.loadingMessage.isEmpty ||
                                playlistState.loadingMessage
                                    .contains('Removing audio'))) {
                          return const Center(
                              child: CircularProgressIndicator(
                                  color: ColorName.primaryColor));
                        }

                        return RefreshIndicator(
                          onRefresh: _onRefresh,
                          color: ColorName.primaryColor,
                          backgroundColor: ColorName.darkColor,
                          child: Builder(builder: (context) {
                            if (playlistState is PlaylistOperationSuccess &&
                                playlistState.playlist.id ==
                                    widget.playlistId) {
                              final playlist = playlistState.playlist;
                              if (playlist.audios.isEmpty) {
                                return LayoutBuilder(
                                    builder: (context, constraints) {
                                  return SingleChildScrollView(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    child: ConstrainedBox(
                                      constraints: BoxConstraints(
                                          minHeight: constraints.maxHeight),
                                      child: Center(
                                        child: Container(
                                          padding: const EdgeInsets.all(20.0),
                                          margin: const EdgeInsets.all(20.0),
                                          decoration: BoxDecoration(
                                            color: ColorName.darkColor
                                                .withValues(alpha: 0.75),
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(Icons.music_off_outlined,
                                                  size: 70,
                                                  color:
                                                      ColorName.primaryColor),
                                              const SizedBox(height: 20),
                                              Text('This playlist is empty.',
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .headlineSmall
                                                      ?.copyWith(
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: Colors.white
                                                              .withValues(
                                                                  alpha: 0.9)),
                                                  textAlign: TextAlign.center),
                                              const SizedBox(height: 12),
                                              Text('Pull down to refresh.',
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .titleMedium
                                                      ?.copyWith(
                                                          color: Colors.white
                                                              .withValues(
                                                                  alpha: 0.7)),
                                                  textAlign: TextAlign.center),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                });
                              }
                              return ListView.builder(
                                physics: const AlwaysScrollableScrollPhysics(),
                                padding: const EdgeInsets.only(
                                    left: 12.0,
                                    right: 12.0,
                                    top: 8.0,
                                    bottom: 20.0),
                                itemCount: playlist.audios.length,
                                itemBuilder: (context, index) {
                                  final audioItem = playlist.audios[index];
                                  return AudioListItem(
                                      audioItem: audioItem,
                                      playlistId: playlist.id);
                                },
                              );
                            }
                            if (playlistState is PlaylistFailure) {
                              return LayoutBuilder(
                                  builder: (context, constraints) {
                                return SingleChildScrollView(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(
                                        minHeight: constraints.maxHeight),
                                    child: Center(
                                      child: Container(
                                        padding: const EdgeInsets.all(20.0),
                                        margin: const EdgeInsets.all(20.0),
                                        decoration: BoxDecoration(
                                          color: Theme.of(context)
                                              .cardColor
                                              .withValues(alpha: 0.85),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                                Icons.error_outline_rounded,
                                                color: Colors.redAccent,
                                                size: 70),
                                            const SizedBox(height: 20),
                                            Text('Failed to Load Playlist',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .headlineSmall
                                                    ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.bold),
                                                textAlign: TextAlign.center),
                                            const SizedBox(height: 12),
                                            Text(playlistState.reason,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleMedium,
                                                textAlign: TextAlign.center),
                                            const SizedBox(height: 24),
                                            ElevatedButton(
                                              onPressed: _onRefresh,
                                              style: ElevatedButton.styleFrom(
                                                  backgroundColor:
                                                      ColorName.primaryColor,
                                                  foregroundColor:
                                                      Colors.black),
                                              child: const Text('Retry'),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              });
                            }
                            return SingleChildScrollView(
                                physics: const AlwaysScrollableScrollPhysics(),
                                child: SizedBox(
                                  height:
                                      MediaQuery.of(context).size.height * 0.8,
                                  child: const Center(
                                      child: TextWidget(
                                          text: "Pull down to refresh...",
                                          color: Colors.white54)),
                                ));
                          }),
                        );
                      },
                    ),
                  ],
                ),
              ),
              if (isNowPlayingBarVisible)
                _buildNowPlayingBar(context, audioState),
            ],
          );
        },
      ),
    );
  }
}
