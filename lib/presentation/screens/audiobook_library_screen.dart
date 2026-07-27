import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:yerase/config/router.dart';
import 'package:go_router/go_router.dart';
import 'package:yerase/bloc/auth/auth_bloc.dart';
import 'package:yerase/data/get_me_model.dart';
import 'package:yerase/bloc/subscription/subscription_bloc.dart';
import 'package:yerase/data/subscription_models.dart';
import 'package:yerase/core/settings/settings.dart';
import 'package:yerase/bloc/audiobooks/audiobook_bloc.dart';
import 'package:yerase/bloc/audiobooks/audiobook_event.dart';
import 'package:yerase/bloc/audiobooks/audiobook_state.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/presentation/widgets/background_image_widget.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';
import 'package:yerase/utils/string_utils.dart';
import 'package:yerase/core/constants/url_constants.dart';
import '../widgets/audiobook_list_item_widget.dart';
import 'package:yerase/core/utils/show_snackbar.dart' as app_snackbar;
import 'package:yerase/presentation/widgets/confirmation_dialog_bottom_sheet.dart';

String _formatAudioDurationScreen(Duration duration) {
  if (duration <= Duration.zero) return '0:00';
  final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  if (duration.inHours > 0) {
    return '${duration.inHours}:$minutes:$seconds';
  }
  return '$minutes:$seconds';
}

class AudiobookLibraryScreen extends StatelessWidget {
  const AudiobookLibraryScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return const _AudiobookLibraryView();
  }
}

class _AudiobookLibraryView extends StatefulWidget {
  const _AudiobookLibraryView();
  @override
  State<_AudiobookLibraryView> createState() => _AudiobookLibraryViewState();
}

enum _ScreenAudiobookAccessStatus {
  unknown,
  loadingCriticalData,
  noSubscriptionFound,
  subscriptionLacksAudiobook,
  fullAudiobookAccess,
  authError,
  subscriptionError,
}

class _AudiobookLibraryViewState extends State<_AudiobookLibraryView> {
  final ScrollController _timedTextScrollController = ScrollController();
  final ScrollController _listScrollController = ScrollController();

  _ScreenAudiobookAccessStatus _accessStatus =
      _ScreenAudiobookAccessStatus.unknown;
  String _screenInfoMessage = "";

  UserProfile? _currentUserProfile;
  SubscriptionDetail? _activeSubscription;

  bool _isLoadingAuth = false;
  bool _isLoadingSubscription = false;
  bool _isScreenInitialized = false;
  bool _subscriptionPromptShown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_isScreenInitialized) {
        _initiateDataFetchingSequence();
      }
    });
  }

  void setStateIfMounted(VoidCallback fn) {
    if (mounted) setState(fn);
  }

  Future<void> _initiateDataFetchingSequence() async {
    if (!mounted) return;
    if (_isScreenInitialized &&
        (_isLoadingAuth ||
            (_isLoadingSubscription && _currentUserProfile != null))) {
      log("[AudiobookLibScreen] Data fetching already in progress. Skipping.",
          name: "AudiobookLibraryScreen");
      return;
    }

    log("[AudiobookLibScreen] Initiating data fetching sequence. Current AccessStatus: $_accessStatus",
        name: "AudiobookLibraryScreen");
    _isScreenInitialized = true;
    _subscriptionPromptShown = false;

    setStateIfMounted(() {
      _accessStatus = _ScreenAudiobookAccessStatus.loadingCriticalData;
      _isLoadingAuth = true;
      _isLoadingSubscription = false;
      _screenInfoMessage = "";
      _currentUserProfile = null;
      _activeSubscription = null;
    });

    context
        .read<AudioBookBloc>()
        .add(const LoadAudioBooks(forceFullRefresh: true));

    final authState = BlocProvider.of<AuthBloc>(context, listen: false).state;
    if (authState is UserProfileLoaded) {
      log("[AudiobookLibScreen] AuthBloc already has UserProfile.",
          name: "AudiobookLibraryScreen");
      _handleUserProfileLoaded(authState.userProfile);
    } else {
      log("[AudiobookLibScreen] AuthBloc needs UserProfile. Attempting fetch via email.",
          name: "AudiobookLibraryScreen");
      String? emailToFetchProfile = await Settings.getUserEmail();
      if (emailToFetchProfile != null && emailToFetchProfile.isNotEmpty) {
        context
            .read<AuthBloc>()
            .add(FetchUserProfile(email: emailToFetchProfile));
      } else {
        log("[AudiobookLibScreen] No email for profile fetch. Proceeding as anonymous/logged-out.",
            name: "AudiobookLibraryScreen");
        setStateIfMounted(() => _isLoadingAuth = false);
        _determineAccessStatus();
      }
    }
  }

  void _handleUserProfileLoaded(UserProfile userProfile) {
    if (!mounted) return;
    final userId = userProfile.userId.toString();
    log("[AudiobookLibScreen] User profile processed by screen. UserID: $userId. Old UserID: ${_currentUserProfile?.userId}",
        name: "AudiobookLibraryScreen");

    bool userChanged = _currentUserProfile?.userId != userProfile.userId;

    setStateIfMounted(() {
      _currentUserProfile = userProfile;
      _isLoadingAuth = false;
    });

    if (userId.isNotEmpty) {
      if (userChanged || _activeSubscription?.user.id.toString() != userId) {
        log("[AudiobookLibScreen] User changed or no sub for current user. Dispatching FetchUserActiveSubscription for UserID: $userId",
            name: "AudiobookLibraryScreen");
        _dispatchSubscriptionFetch(userId);
      } else {
        log("[AudiobookLibScreen] User profile re-confirmed, subscription already known for this user. Determining access status.",
            name: "AudiobookLibraryScreen");
        _determineAccessStatus();
      }
    } else {
      log("[AudiobookLibScreen] UserID is null/empty after profile load. Cannot fetch subscription.",
          name: "AudiobookLibraryScreen");
      setStateIfMounted(() {
        _activeSubscription = null;
        _isLoadingSubscription = false;
      });
      _determineAccessStatus();
    }
  }

  void _dispatchSubscriptionFetch(String userId) {
    if (!mounted) return;
    log("[AudiobookLibScreen] Dispatching FetchUserActiveSubscription for UserID: $userId",
        name: "AudiobookLibraryScreen");
    setStateIfMounted(() {
      _isLoadingSubscription = true;
      _activeSubscription = null;
    });
    context
        .read<SubscriptionBloc>()
        .add(FetchUserActiveSubscription(userId: userId));
  }

  void _handleSubscriptionResult(SubscriptionDetail? subscriptionDetail,
      _ScreenAudiobookAccessStatus statusOnError, String? message) {
    if (!mounted) return;
    log("[AudiobookLibScreen] Subscription result received. Detail: ${subscriptionDetail != null}, StatusOnError: $statusOnError, Message: $message",
        name: "AudiobookLibraryScreen");
    setStateIfMounted(() {
      _activeSubscription = subscriptionDetail;
      _isLoadingSubscription = false;
      if (statusOnError != _ScreenAudiobookAccessStatus.unknown) {
        _accessStatus = statusOnError;
        _screenInfoMessage =
            message ?? "Could not retrieve subscription details.";
      }
    });
    _determineAccessStatus();
  }

  void _determineAccessStatus() {
    if (!mounted) return;
    if (_isLoadingAuth || _isLoadingSubscription) {
      log("[AudiobookLibScreen] Determining Access Status SKIPPED - critical data still loading. Auth: $_isLoadingAuth, Sub: $_isLoadingSubscription",
          name: "AudiobookLibraryScreen");
      setStateIfMounted(() {
        _accessStatus = _ScreenAudiobookAccessStatus.loadingCriticalData;
        if (_screenInfoMessage.isEmpty)
          _screenInfoMessage = "Loading user details...";
      });
      return;
    }

    log("[AudiobookLibScreen] Determining Final Access Status... User: ${_currentUserProfile != null}, Sub: ${_activeSubscription != null}, PrevMessage: '$_screenInfoMessage', CurrentAccessState: $_accessStatus",
        name: "AudiobookLibraryScreen");

    _ScreenAudiobookAccessStatus determinedStatus;
    String determinedMessage = "";

    if (_accessStatus == _ScreenAudiobookAccessStatus.authError ||
        _accessStatus == _ScreenAudiobookAccessStatus.subscriptionError) {
      determinedStatus = _accessStatus;
      determinedMessage = _screenInfoMessage;
    } else if (_currentUserProfile == null) {
      determinedStatus = _ScreenAudiobookAccessStatus.noSubscriptionFound;
      determinedMessage = "Login to access full features and previews.";
    } else if (_activeSubscription == null) {
      determinedStatus = _ScreenAudiobookAccessStatus.noSubscriptionFound;
      determinedMessage =
          "No active subscription found. Subscribe to enjoy audiobooks!";
    } else {
      if (!_activeSubscription!.isConfirmed) {
        determinedStatus =
            _ScreenAudiobookAccessStatus.subscriptionLacksAudiobook;
        determinedMessage =
            "Your subscription (Package: '${_activeSubscription!.package.name}') is currently '${_activeSubscription!.status}'. A confirmed subscription is required for full access.";
      } else {
        bool hasAudiobookEntity = _activeSubscription!.package.entity.any((e) {
          final entityLower = e.trim().toLowerCase();
          return entityLower == 'audio book' ||
              entityLower == 'audiobook' ||
              entityLower == 'audio books';
        });

        if (hasAudiobookEntity) {
          determinedStatus = _ScreenAudiobookAccessStatus.fullAudiobookAccess;
          determinedMessage = "";
        } else {
          determinedStatus =
              _ScreenAudiobookAccessStatus.subscriptionLacksAudiobook;
          determinedMessage =
              "Your current package ('${_activeSubscription!.package.name}') does not include audiobook access. Please upgrade your plan.";
        }
      }
    }

    setStateIfMounted(() {
      _accessStatus = determinedStatus;
      _screenInfoMessage = determinedMessage;
    });

    _showSubscriptionPromptIfNeeded();

    log("[AudiobookLibScreen] Final Access Status: $_accessStatus. Message: '$_screenInfoMessage'",
        name: "AudiobookLibraryScreen");
    log("----------------------------------------------------------",
        name: "AudiobookLibraryScreen");
  }

  void _showSubscriptionPromptIfNeeded() {
    if (!mounted || _subscriptionPromptShown) return;
    if (_isLoadingAuth || _isLoadingSubscription) return;

    if (_accessStatus ==
            _ScreenAudiobookAccessStatus.subscriptionLacksAudiobook &&
        _activeSubscription != null) {
      setStateIfMounted(() => _subscriptionPromptShown = true);
      showReusableConfirmationBottomSheet(
        context: context,
        iconData: Icons.upgrade_rounded,
        iconColor: ColorName.primaryColor,
        title: 'Upgrade Required',
        description: _screenInfoMessage.isNotEmpty
            ? _screenInfoMessage
            : "Your current package ('${_activeSubscription!.package.name}') doesn't include full audiobook access. Upgrade your plan to listen to all audiobooks.",
        actions: [
          BottomSheetAction(
            text: 'CANCEL',
            onPressed: () {},
            isPrimary: false,
          ),
          BottomSheetAction(
            text: 'UPGRADE PLAN',
            onPressed: () => context.pushNamed(RouteName.subscriptionDetail),
            isPrimary: true,
          ),
        ],
      );
    } else if (_accessStatus ==
            _ScreenAudiobookAccessStatus.noSubscriptionFound &&
        _currentUserProfile != null &&
        _activeSubscription == null) {
      setStateIfMounted(() => _subscriptionPromptShown = true);
      showReusableConfirmationBottomSheet(
        context: context,
        iconData: Icons.library_music_outlined,
        iconColor: ColorName.primaryColor,
        title: 'Subscription Needed',
        description: _screenInfoMessage.isNotEmpty
            ? _screenInfoMessage
            : "Subscribe to a package to unlock our full library of audiobooks and enjoy unlimited listening.",
        actions: [
          BottomSheetAction(
            text: 'CANCEL',
            onPressed: () {},
            isPrimary: false,
          ),
          BottomSheetAction(
            text: 'VIEW PLANS',
            onPressed: () => context.pushNamed(RouteName.packages),
            isPrimary: true,
          ),
        ],
      );
    }
  }

  @override
  void dispose() {
    _timedTextScrollController.dispose();
    _listScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const TextWidget(
            text: 'Audiobook Library',
            color: Colors.white,
            fontSize: 20,
            weight: FontWeight.bold),
        backgroundColor: ColorName.darkColor.withValues(alpha: 0.85),
        elevation: 2,
        leading: GoRouter.of(context).canPop()
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.goNamed(RouteName.shellHome),
              )
            : null,
      ),
      backgroundColor: Colors.transparent,
      body: MultiBlocListener(
        listeners: [
          BlocListener<AuthBloc, AuthState>(
            listener: (context, authState) {
              log("[AudiobookLibScreen][AuthBloc Listener] State: $authState.",
                  name: "AudiobookLibraryScreen");
              if (!mounted) return;
              setStateIfMounted(
                  () => _isLoadingAuth = authState is UserProfileLoading);

              if (authState is UserProfileLoaded) {
                _handleUserProfileLoaded(authState.userProfile);
              } else if (authState is UserProfileError) {
                log("[AudiobookLibScreen][AuthBloc Listener] UserProfileError: ${authState.message}",
                    name: "AudiobookLibraryScreen");
                setStateIfMounted(() {
                  _isLoadingAuth = false;
                  _accessStatus = _ScreenAudiobookAccessStatus.authError;
                  _screenInfoMessage =
                      authState.message ?? "Failed to load user profile.";
                });
                _determineAccessStatus();
              } else if (authState is AuthStateInitial ||
                  authState is LogoutSuccess) {
                log("[AudiobookLibScreen][AuthBloc Listener] Auth Reset/Logout. Re-initiating.",
                    name: "AudiobookLibraryScreen");
                _isScreenInitialized = false;
                _initiateDataFetchingSequence();
              }
            },
          ),
          BlocListener<SubscriptionBloc, SubscriptionState>(
            listener: (context, subscriptionState) {
              log("[AudiobookLibScreen][SubscriptionBloc Listener] State: $subscriptionState.",
                  name: "AudiobookLibraryScreen");
              if (!mounted) return;
              setStateIfMounted(() => _isLoadingSubscription =
                  subscriptionState is SubscriptionLoading);

              if (subscriptionState is UserSubscriptionLoaded) {
                _handleSubscriptionResult(subscriptionState.subscriptionDetail,
                    _ScreenAudiobookAccessStatus.unknown, null);
              } else if (subscriptionState is NotSubscribed) {
                _handleSubscriptionResult(
                    null,
                    _ScreenAudiobookAccessStatus.noSubscriptionFound,
                    subscriptionState.message);
              } else if (subscriptionState is SubscriptionError) {
                setStateIfMounted(() {
                  _isLoadingSubscription = false;
                  _accessStatus =
                      _ScreenAudiobookAccessStatus.subscriptionError;
                  _screenInfoMessage = subscriptionState.message;
                });
                _handleSubscriptionResult(
                    null,
                    _ScreenAudiobookAccessStatus.subscriptionError,
                    subscriptionState.message);
              }
            },
          ),
        ],
        child: Stack(children: [
          const BackgroundImageWidget(),
          BlocConsumer<AudioBookBloc, AudioBookState>(
            listener: (context, audioState) {
              if (audioState is AudioBookError) {
                app_snackbar.showSnackBar(
                    context, 'Error loading library: ${audioState.message}',
                    isError: true);
              } else if (audioState is AudioBookLoaded) {
                if (audioState.playbackError != null &&
                    audioState.playbackError!.isNotEmpty) {
                  app_snackbar.showSnackBar(
                      context, 'Playback Error: ${audioState.playbackError}',
                      isError: true);
                }
              }
            },
            builder: (context, audioState) {
              if ((_accessStatus ==
                          _ScreenAudiobookAccessStatus.loadingCriticalData &&
                      (_isLoadingAuth || _isLoadingSubscription)) ||
                  (_accessStatus == _ScreenAudiobookAccessStatus.unknown &&
                      !_isScreenInitialized)) {
                log("[AudiobookLibScreen Build] PRIORITY 1: Critical Data Loader. Access: $_accessStatus, isAuthLoading: $_isLoadingAuth, isSubLoading: $_isLoadingSubscription, isScreenInit: $_isScreenInitialized",
                    name: "AudiobookLibraryScreen");
                return const Center(
                    child: CircularProgressIndicator(
                        color: ColorName.primaryColor));
              }
              if ((_accessStatus == _ScreenAudiobookAccessStatus.authError ||
                      _accessStatus ==
                          _ScreenAudiobookAccessStatus.subscriptionError) &&
                  _screenInfoMessage.isNotEmpty) {
                log("[AudiobookLibScreen Build] PRIORITY 2: Auth/Subscription Error View. Message: $_screenInfoMessage",
                    name: "AudiobookLibraryScreen");
                return _buildErrorView(_screenInfoMessage);
              }
              if (audioState is AudioBookInitial ||
                  audioState is AudioBookLoading) {
                log("[AudiobookLibScreen Build] PRIORITY 3: AudioBookBloc Initial/Loading. State: $audioState",
                    name: "AudiobookLibraryScreen");
                return const Center(
                    child: CircularProgressIndicator(
                        color: ColorName.primaryColor));
              }
              if (audioState is AudioBookError) {
                log("[AudiobookLibScreen Build] PRIORITY 4: AudioBookBloc Error. Message: ${audioState.message}",
                    name: "AudiobookLibraryScreen");
                return _buildErrorView(
                    'Failed to load audiobooks: ${audioState.message}');
              }
              if (audioState is AudioBookLoaded) {
                log("[AudiobookLibScreen Build] MAIN CONTENT: AudioBookLoaded. Count: ${audioState.audioBooks.length}. Access: $_accessStatus",
                    name: "AudiobookLibraryScreen");
                if (audioState.audioBooks.isEmpty) {
                  return _buildEmptyOrPromptView(audioState);
                }
                return Column(
                  children: [
                    if (audioState.activeAudiobookObject != null &&
                        audioState.activeAudioSourceType ==
                            AudioSourceType.sliced &&
                        (_accessStatus ==
                                _ScreenAudiobookAccessStatus
                                    .subscriptionLacksAudiobook ||
                            (_accessStatus ==
                                    _ScreenAudiobookAccessStatus
                                        .noSubscriptionFound &&
                                _currentUserProfile != null)))
                      _buildContextualSubscriptionPrompt(),
                    Expanded(
                      child: RefreshIndicator(
                        color: ColorName.primaryColor,
                        backgroundColor: ColorName.darkColor,
                        onRefresh: () async {
                          _isScreenInitialized = false;
                          _initiateDataFetchingSequence();
                        },
                        child: ListView.builder(
                          controller: _listScrollController,
                          padding: const EdgeInsets.symmetric(
                              vertical: 8.0, horizontal: 16.0),
                          itemCount: audioState.audioBooks.length,
                          itemBuilder: (context, index) {
                            final audiobook = audioState.audioBooks[index];
                            String itemButtonText;
                            AudioSourceType itemSourceType;
                            VoidCallback? itemOnTapAction;
                            bool canPlayItem = true;
                            switch (_accessStatus) {
                              case _ScreenAudiobookAccessStatus
                                    .fullAudiobookAccess:
                                itemButtonText = "Play Full";
                                itemSourceType = AudioSourceType.full;
                                break;
                              case _ScreenAudiobookAccessStatus
                                    .subscriptionLacksAudiobook:
                                itemButtonText =
                                    audiobook.slicedAudio.isNotEmpty
                                        ? "Play Preview"
                                        : "Upgrade for Full";
                                itemSourceType =
                                    audiobook.slicedAudio.isNotEmpty
                                        ? AudioSourceType.sliced
                                        : AudioSourceType.full;
                                canPlayItem = audiobook.slicedAudio.isNotEmpty;
                                break;
                              case _ScreenAudiobookAccessStatus
                                    .noSubscriptionFound:
                                if (_currentUserProfile != null) {
                                  itemButtonText =
                                      audiobook.slicedAudio.isNotEmpty
                                          ? "Play Preview"
                                          : "Subscribe for Full";
                                  itemSourceType =
                                      audiobook.slicedAudio.isNotEmpty
                                          ? AudioSourceType.sliced
                                          : AudioSourceType.full;
                                  canPlayItem =
                                      audiobook.slicedAudio.isNotEmpty;
                                } else {
                                  itemButtonText =
                                      audiobook.slicedAudio.isNotEmpty
                                          ? "Play Preview"
                                          : "Login for Full";
                                  itemSourceType =
                                      audiobook.slicedAudio.isNotEmpty
                                          ? AudioSourceType.sliced
                                          : AudioSourceType.full;
                                  canPlayItem =
                                      audiobook.slicedAudio.isNotEmpty;
                                }
                                break;
                              default:
                                itemButtonText = "Verifying...";
                                itemSourceType = AudioSourceType.sliced;
                                canPlayItem = false;
                                break;
                            }
                            if (audioState.activeAudioId == audiobook.id) {
                              if (audioState.playbackStatus ==
                                  PlaybackUiStatus.playing) {
                                itemButtonText = "Pause";
                              } else if (audioState.playbackStatus ==
                                  PlaybackUiStatus.loading)
                                itemButtonText = "Loading...";
                              else if (audioState.playbackStatus ==
                                      PlaybackUiStatus.paused &&
                                  canPlayItem)
                                itemButtonText =
                                    (audioState.activeAudioSourceType ==
                                            AudioSourceType.full)
                                        ? "Resume Full"
                                        : "Resume Preview";
                              else if (audioState.playbackStatus ==
                                      PlaybackUiStatus.completed &&
                                  canPlayItem)
                                itemButtonText =
                                    (audioState.activeAudioSourceType ==
                                            AudioSourceType.full)
                                        ? "Replay Full"
                                        : "Replay Preview";
                            }

                            itemOnTapAction = () {
                              if (canPlayItem) {
                                context
                                    .read<AudioBookBloc>()
                                    .add(TogglePlayPause(
                                      audioBookId: audiobook.id,
                                      audiobook: audiobook,
                                      sourceType: itemSourceType,
                                    ));
                              } else {
                                _showSubscriptionPromptIfNeeded();
                                if (_accessStatus ==
                                        _ScreenAudiobookAccessStatus
                                            .noSubscriptionFound &&
                                    _currentUserProfile == null &&
                                    !audiobook.slicedAudio.isNotEmpty) {
                                  app_snackbar.showSnackBar(context,
                                      "Please login to play full audio or see previews.",
                                      isError: false);
                                }
                              }
                            };

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: AudiobookListItemWidget(
                                audiobook: audiobook,
                                isActive:
                                    audioState.activeAudioId == audiobook.id,
                                playbackStatus:
                                    audioState.activeAudioId == audiobook.id
                                        ? audioState.playbackStatus
                                        : PlaybackUiStatus.initial,
                                buttonText: itemButtonText,
                                onPlayPauseTapped: itemOnTapAction,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    if (audioState.activeAudiobookObject != null &&
                        audioState.playbackStatus != PlaybackUiStatus.initial &&
                        !((audioState.playbackStatus ==
                                    PlaybackUiStatus.stopped ||
                                audioState.playbackStatus ==
                                    PlaybackUiStatus.completed) &&
                            audioState.activeAudioId == null))
                      _buildNowPlayingBar(context, audioState),
                  ],
                );
              }

              log("[AudiobookLibScreen Build] Fallback: Unhandled state combination. Access: $_accessStatus, Audio: $audioState",
                  name: "AudiobookLibraryScreen");
              return _buildErrorView(
                  "An unexpected error occurred. Please refresh.");
            },
          ),
        ]),
      ),
    );
  }

  Widget _buildContextualSubscriptionPrompt() {
    String message;
    String buttonText;
    VoidCallback onPressed;

    if (_accessStatus ==
            _ScreenAudiobookAccessStatus.subscriptionLacksAudiobook &&
        _activeSubscription != null) {
      message = "Listening to preview. Upgrade for full audio.";
      buttonText = "Upgrade";
      onPressed = () => context.pushNamed(RouteName.subscriptionDetail);
    } else if (_accessStatus ==
            _ScreenAudiobookAccessStatus.noSubscriptionFound &&
        _currentUserProfile != null) {
      message = "Listening to preview. Subscribe for full audio.";
      buttonText = "View Plans";
      onPressed = () => context.pushNamed(RouteName.packages);
    } else {
      return const SizedBox.shrink();
    }

    return Material(
      color: ColorName.darkColor.withValues(alpha: 0.9),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
                _accessStatus ==
                        _ScreenAudiobookAccessStatus.subscriptionLacksAudiobook
                    ? Icons.upgrade_rounded
                    : Icons.library_add_check_outlined,
                color: ColorName.primaryColor.withValues(alpha: 0.9),
                size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: TextWidget(
                text: message,
                color: Colors.white.withValues(alpha: 0.85),
                fontSize: 13,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: ColorName.primaryColor,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                textStyle:
                    const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
                minimumSize: const Size(0, 32),
              ),
              onPressed: onPressed,
              child: TextWidget(text: buttonText, color: ColorName.darkColor),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildErrorView(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.redAccent, size: 48),
            const SizedBox(height: 16),
            TextWidget(
                text: message,
                color: Colors.white70,
                textAlign: TextAlign.center,
                fontSize: 14,
                lineHeight: 1.4),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: ColorName.primaryColor,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 10)),
              onPressed: () {
                _isScreenInitialized = false;
                _initiateDataFetchingSequence();
              },
              child: const TextWidget(
                  text: 'Retry', color: Colors.white, weight: FontWeight.bold),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyOrPromptView(AudioBookLoaded audioState) {
    String title = "Library is Empty";
    String message = "No audiobooks are currently available.";
    String? buttonText;
    VoidCallback? onPressed;
    IconData iconData = Icons.library_music_outlined;
    Color iconColor = Colors.grey[700]!;

    if (_accessStatus == _ScreenAudiobookAccessStatus.noSubscriptionFound) {
      if (_currentUserProfile != null) {
        title = "Subscription Required";
        message = _screenInfoMessage.isNotEmpty
            ? _screenInfoMessage
            : "Subscribe to a package to access our audiobook library.";
        buttonText = "View Package Plans";
        iconData = Icons.lock_outline_rounded;
        iconColor = ColorName.primaryColor.withValues(alpha: 0.7);
        onPressed = () => context.pushNamed(RouteName.packages);
      } else {
        title = "Login Required";
        message = _screenInfoMessage.isNotEmpty
            ? _screenInfoMessage
            : "Login or sign up to subscribe and unlock audiobooks.";
        buttonText = "Login / Sign Up";
        iconData = Icons.login_rounded;
        iconColor = ColorName.primaryColor.withValues(alpha: 0.7);
        onPressed = () {
          context.pushNamed(RouteName.login);
          app_snackbar.showSnackBar(context, "Redirecting to login...",
              isError: false);
        };
      }
    } else if (_accessStatus ==
        _ScreenAudiobookAccessStatus.subscriptionLacksAudiobook) {
      title = "Upgrade Your Plan";
      message = _screenInfoMessage.isNotEmpty
          ? _screenInfoMessage
          : "Your current subscription doesn't include full audiobook access. Upgrade to listen!";
      buttonText = "Upgrade Package";
      iconData = Icons.upgrade_rounded;
      iconColor = ColorName.primaryColor.withValues(alpha: 0.7);
      onPressed = () => context.pushNamed(RouteName.subscriptionDetail);
    } else if (_accessStatus ==
            _ScreenAudiobookAccessStatus.fullAudiobookAccess &&
        audioState.audioBooks.isEmpty) {
      buttonText = "Refresh";
      onPressed = () {
        _isScreenInitialized = false;
        _initiateDataFetchingSequence();
      };
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(iconData, color: iconColor, size: 60),
            const SizedBox(height: 20),
            TextWidget(
                text: title,
                color: Colors.white,
                fontSize: 18,
                weight: FontWeight.bold,
                textAlign: TextAlign.center),
            const SizedBox(height: 10),
            TextWidget(
                text: message,
                color: Colors.white70,
                textAlign: TextAlign.center,
                fontSize: 14,
                lineHeight: 1.4),
            if (buttonText != null && onPressed != null) ...[
              const SizedBox(height: 25),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: ColorName.primaryColor,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12)),
                onPressed: onPressed,
                child: TextWidget(
                    text: buttonText,
                    color: ColorName.darkColor,
                    weight: FontWeight.bold),
              ),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildNowPlayingBar(BuildContext context, AudioBookLoaded state) {
    final audiobook = state.activeAudiobookObject!;
    final String thumbnailUrl = audiobook.thumbnail.startsWith('http')
        ? audiobook.thumbnail
        : getAudiobookThumbnailUrl + audiobook.thumbnail;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (state.currentHighlightedSegmentIndex != null &&
          state.currentTimedText.isNotEmpty &&
          state.currentHighlightedSegmentIndex! <
              state.currentTimedText.length &&
          _timedTextScrollController.hasClients &&
          _timedTextScrollController.position.hasContentDimensions) {
        double itemExtent = 22.0;
        double containerHeight = 50.0;
        double targetOffset =
            (state.currentHighlightedSegmentIndex! * itemExtent) -
                (containerHeight / 2) +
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

    return GestureDetector(
      onTap: () {
        log("[AudiobookLibScreen][NowPlayingBar] Tapped. Navigating to AudioPlayerScreen for ${audiobook.id}",
            name: "AudiobookLibraryScreen");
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
                        if (state.playbackStatus == PlaybackUiStatus.loading)
                          const TextWidget(
                              text: "Loading...",
                              color: Colors.white70,
                              fontSize: 13)
                        else if (state.playbackStatus ==
                                PlaybackUiStatus.error &&
                            state.playbackError != null)
                          TextWidget(
                              text: "Error: ${state.playbackError}",
                              color: Colors.orangeAccent.shade200,
                              fontSize: 13,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis)
                        else
                          TextWidget(
                              text: capitalizeWords(audiobook.category.name),
                              color: Colors.white.withValues(alpha: 0.65),
                              fontSize: 13),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (state.playbackStatus == PlaybackUiStatus.loading)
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
                        state.playbackStatus == PlaybackUiStatus.playing
                            ? Icons.pause_circle_filled_rounded
                            : (state.playbackStatus ==
                                    PlaybackUiStatus.completed
                                ? Icons.replay_circle_filled_rounded
                                : Icons.play_circle_fill_rounded),
                        color: ColorName.primaryColor,
                        size: 40,
                      ),
                      onPressed: () {
                        AudioSourceType? typeToContinueWith =
                            state.activeAudioSourceType;
                        context.read<AudioBookBloc>().add(TogglePlayPause(
                              audioBookId: audiobook.id,
                              audiobook: audiobook,
                              sourceType: typeToContinueWith,
                            ));
                      },
                    ),
                ],
              ),
              if (state.playbackStatus != PlaybackUiStatus.loading &&
                  state.playbackStatus != PlaybackUiStatus.initial &&
                  state.totalDuration > Duration.zero) ...[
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
                          value: state.currentPosition.inMilliseconds
                              .toDouble()
                              .clamp(
                                  0.0,
                                  state.totalDuration.inMilliseconds > 0
                                      ? state.totalDuration.inMilliseconds
                                          .toDouble()
                                      : 0.0),
                          min: 0.0,
                          max: state.totalDuration.inMilliseconds > 0
                              ? state.totalDuration.inMilliseconds.toDouble()
                              : 1.0,
                          onChanged: (state.playbackStatus ==
                                      PlaybackUiStatus.playing ||
                                  state.playbackStatus ==
                                      PlaybackUiStatus.paused ||
                                  state.playbackStatus ==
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
                                    state.currentPosition),
                                color: Colors.white.withValues(alpha: 0.6),
                                fontSize: 11),
                            TextWidget(
                                text: _formatAudioDurationScreen(
                                    state.totalDuration),
                                color: Colors.white.withValues(alpha: 0.6),
                                fontSize: 11),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (state.currentTimedText.isNotEmpty &&
                  (state.playbackStatus == PlaybackUiStatus.playing ||
                      state.playbackStatus == PlaybackUiStatus.paused)) ...[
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
                    controller: _timedTextScrollController,
                    thumbVisibility: false,
                    thickness: 2.0,
                    radius: const Radius.circular(2.0),
                    child: ListView.builder(
                      controller: _timedTextScrollController,
                      padding: EdgeInsets.zero,
                      itemCount: state.currentTimedText.length,
                      itemBuilder: (context, index) {
                        final segment = state.currentTimedText[index];
                        final isHighlighted =
                            index == state.currentHighlightedSegmentIndex;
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
              ] else if (state.activeAudiobookObject != null &&
                  state.currentTimedText.isEmpty &&
                  (state.playbackStatus == PlaybackUiStatus.playing ||
                      state.playbackStatus == PlaybackUiStatus.paused))
                Padding(
                  padding: const EdgeInsets.only(top: 8.0, bottom: 4.0),
                  child: TextWidget(
                      text: "Synced text not available.",
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: 12,
                      textAlign: TextAlign.center),
                )
            ],
          ),
        ),
      ),
    );
  }
}
