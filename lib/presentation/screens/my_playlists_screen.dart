import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:yerase/presentation/widgets/background_image_widget.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/utils/string_utils.dart';
import 'package:yerase/bloc/audiobooks/playlist_bloc.dart';
import 'package:yerase/data/playlist_model.dart' as AppPlaylist;
import 'package:yerase/core/utils/show_snackbar.dart' as app_snackbar;
import 'package:yerase/presentation/widgets/confirmation_dialog_bottom_sheet.dart';
import 'package:yerase/core/constants/url_constants.dart';
import '../../config/router.dart';

class MyPlaylistsScreen extends StatefulWidget {
  const MyPlaylistsScreen({super.key});

  @override
  State<MyPlaylistsScreen> createState() => _MyPlaylistsScreenState();
}

class _MyPlaylistsScreenState extends State<MyPlaylistsScreen> {
  @override
  void initState() {
    super.initState();
    context
        .read<PlaylistBloc>()
        .add(const LoadUserPlaylists(isInitialLoad: true));
  }

  void _navigateToPlaylistDetails(AppPlaylist.Playlist playlist) {
    context.goNamed(
      RouteName.playlistDetails,
      pathParameters: {
        'playlistId': playlist.id,
      },
      extra: {
        'initialPlaylistName': capitalizeWords(playlist.name),
      },
    );
  }

  Widget _buildLoadMoreButton(UserPlaylistsLoaded state) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24.0, horizontal: 16.0),
        child: state.isLoadingMore
            ? const SizedBox(
                height: 36,
                child: Center(
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: ColorName.primaryColor)),
              )
            : TextButton.icon(
                onPressed: () {
                  context.read<PlaylistBloc>().add(LoadMoreUserPlaylists());
                },
                icon: Icon(Icons.arrow_circle_down_outlined,
                    color: ColorName.primaryColor.withValues(alpha: 0.8),
                    size: 20),
                label: TextWidget(
                  text: "Show More",
                  color: ColorName.primaryColor.withValues(alpha: 0.9),
                  fontSize: 14,
                  weight: FontWeight.w500,
                ),
                style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    splashFactory: NoSplash.splashFactory,
                    overlayColor: Colors.transparent),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const TextWidget(
          text: 'My Playlists',
          color: Colors.white,
          fontSize: 20,
          weight: FontWeight.bold,
        ),
        backgroundColor: ColorName.darkColor.withValues(alpha: 0.85),
        elevation: 2,
        actions: const [
          SizedBox(width: 48),
        ],
      ),
      body: Stack(
        children: [
          const BackgroundImageWidget(),
          BlocConsumer<PlaylistBloc, PlaylistState>(
            listener: (context, state) {
              if (state is PlaylistFailure) {
                app_snackbar.showSnackBar(
                  context,
                  'Error: ${state.reason}',
                  isError: true,
                );
              } else if (state is PlaylistDeletionSuccess) {
                app_snackbar.showSnackBar(
                  context,
                  state.successMessage,
                  isError: false,
                );
              }
            },
            builder: (context, state) {
              if (state is PlaylistLoading &&
                  state.loadingMessage.contains('Loading playlists...')) {
                return const Center(
                    child: CircularProgressIndicator(
                        color: ColorName.primaryColor));
              }

              if (state is UserPlaylistsLoaded) {
                if (state.playlists.isEmpty && !state.isLoadingMore) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.queue_music_rounded,
                            size: 60, color: Colors.grey[700]),
                        const SizedBox(height: 16),
                        const TextWidget(
                            text: "No Playlists Yet",
                            fontSize: 18,
                            weight: FontWeight.w600,
                            color: Colors.white),
                        const SizedBox(height: 8),
                        TextWidget(
                            text: "Create a playlist to see it here.",
                            color: Colors.white.withValues(alpha: 0.7),
                            textAlign: TextAlign.center,
                            fontSize: 14),
                        const SizedBox(height: 20),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          label: const TextWidget(text: "Try Refreshing"),
                          onPressed: () {
                            context.read<PlaylistBloc>().add(
                                const LoadUserPlaylists(isInitialLoad: true));
                          },
                          style: ElevatedButton.styleFrom(
                              foregroundColor: Colors.black,
                              backgroundColor: ColorName.primaryColor,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 10),
                              textStyle: const TextStyle(
                                  fontSize: 14, fontWeight: FontWeight.w600)),
                        )
                      ],
                    ),
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.only(
                            left: 12.0, right: 12.0, top: 8.0, bottom: 20.0),
                        itemCount: state.playlists.length +
                            (state.hasReachedMax ? 0 : 1),
                        itemBuilder: (BuildContext listContext, int index) {
                          if (index == state.playlists.length &&
                              !state.hasReachedMax) {
                            return _buildLoadMoreButton(state);
                          }
                          if (index < state.playlists.length) {
                            final playlist = state.playlists[index];
                            return Dismissible(
                              key: Key(playlist.id),
                              direction: DismissDirection.endToStart,
                              confirmDismiss: (direction) async {
                                await showReusableConfirmationBottomSheet(
                                  context: context,
                                  iconData: Icons.warning_amber_rounded,
                                  iconColor: Colors.orangeAccent,
                                  title: 'Delete Playlist',
                                  titleColor: Colors.white,
                                  description:
                                      'Are you sure you want to delete the playlist "${capitalizeWords(playlist.name)}"?\nThis action cannot be undone.',
                                  descriptionColor:
                                      Colors.white.withValues(alpha: 0.85),
                                  actions: [
                                    BottomSheetAction(
                                      text: 'CANCEL',
                                      onPressed: () {},
                                      isPrimary: false,
                                    ),
                                    BottomSheetAction(
                                      text: 'DELETE',
                                      onPressed: () {
                                        context.read<PlaylistBloc>().add(
                                            DeleteExistingPlaylist(
                                                playlist.id));
                                      },
                                      isPrimary: true,
                                    ),
                                  ],
                                );
                                return false;
                              },
                              background: Container(
                                decoration: BoxDecoration(
                                  color:
                                      Colors.redAccent.withValues(alpha: 0.85),
                                  borderRadius: BorderRadius.circular(8.0),
                                ),
                                margin:
                                    const EdgeInsets.symmetric(vertical: 6.0),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20.0),
                                alignment: Alignment.centerRight,
                                child: const Icon(Icons.delete_sweep_rounded,
                                    color: Colors.white, size: 28),
                              ),
                              child: _buildPlaylistItemCard(playlist),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                  ],
                );
              }

              if (state is PlaylistFailure) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.error_outline_rounded,
                              color: Colors.redAccent.withValues(alpha: 0.7),
                              size: 48),
                          const SizedBox(height: 16),
                          TextWidget(
                              text: "Failed to load playlists",
                              fontSize: 17,
                              weight: FontWeight.w600,
                              color: Colors.white70),
                          const SizedBox(height: 8),
                          TextWidget(
                              text: state.reason,
                              color: Colors.white.withValues(alpha: 0.6),
                              textAlign: TextAlign.center,
                              fontSize: 13),
                          const SizedBox(height: 20),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.refresh_rounded, size: 18),
                            label: const TextWidget(text: "Retry"),
                            onPressed: () => context.read<PlaylistBloc>().add(
                                const LoadUserPlaylists(isInitialLoad: true)),
                            style: ElevatedButton.styleFrom(
                                backgroundColor: ColorName.primaryColor,
                                foregroundColor: Colors.black,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 24, vertical: 12)),
                          )
                        ]),
                  ),
                );
              }
              return const Center(
                  child: TextWidget(
                      text: "Loading playlists...", color: Colors.white54));
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPlaylistItemCard(AppPlaylist.Playlist playlist) {
    String? displayThumbnailUrl;
    if (playlist.audios.isNotEmpty &&
        playlist.audios.last.thumbnail.isNotEmpty) {
      final lastAudioThumbnail = playlist.audios.last.thumbnail;
      displayThumbnailUrl = lastAudioThumbnail.startsWith('http')
          ? lastAudioThumbnail
          : '$getAudiobookThumbnailUrl$lastAudioThumbnail';
    }

    Widget thumbnailWidget;
    if (displayThumbnailUrl != null && displayThumbnailUrl.isNotEmpty) {
      thumbnailWidget = CachedNetworkImage(
        imageUrl: displayThumbnailUrl,
        width: 56,
        height: 56,
        fit: BoxFit.cover,
        placeholder: (context, url) => Container(
          width: 56,
          height: 56,
          color: Colors.grey[850],
          child: const Center(
              child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                      strokeWidth: 1.5, color: Colors.white30))),
        ),
        errorWidget: (context, url, error) => Container(
          width: 56,
          height: 56,
          color: Colors.grey[800],
          child: Icon(Icons.broken_image_outlined,
              color: Colors.white.withValues(alpha: 0.3), size: 28),
        ),
      );
    } else {
      thumbnailWidget = Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: Colors.grey[850],
          borderRadius: BorderRadius.circular(6.0),
        ),
        child: Icon(Icons.queue_music,
            color: Colors.white.withValues(alpha: 0.4), size: 30),
      );
    }

    String displayName = playlist.name;
    try {
      displayName = capitalizeWords(playlist.name);
    } catch (e) {/* fallback */}

    return Card(
      elevation: 2.0,
      margin: const EdgeInsets.symmetric(vertical: 6.0),
      color: ColorName.darkColor.withValues(alpha: 0.45),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
      child: InkWell(
        onTap: () => _navigateToPlaylistDetails(playlist),
        borderRadius: BorderRadius.circular(8.0),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6.0),
                child: thumbnailWidget,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextWidget(
                      text: displayName,
                      fontSize: 16,
                      weight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: 0.95),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 5),
                    TextWidget(
                      text:
                          "${playlist.audios.length} ${playlist.audios.length == 1 ? 'audiobook' : 'audiobooks'}",
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
