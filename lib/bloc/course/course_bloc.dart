import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/course_model.dart';
import '../../repositories/course_repository.dart' show CourseRepository;

part 'course_event.dart';
part 'course_state.dart';

class CourseBloc extends Bloc<CourseEvent, CourseState> {
  final CourseRepository courseRepository;
  List<Course> _loadedCoursesInternal =
      []; // Internal cache of all currently loaded courses
  bool _canLoadMoreInternal = true; // Internal flag

  // These configure how the pageSize increases
  final int
      _basePageSize; // The number of items to load initially / for a filter refresh
  final int
      _pageSizeIncrement; // How many *more* items to add to the total when "loading more"

  int _currentApiPageSizeToRequest;

  CourseBloc({
    required this.courseRepository,
    int initialPageSize = 10, // Default for first load
    int loadMorePageSizeIncrement =
        10, // Default for how much to increase page_size by
  })  : _basePageSize = initialPageSize,
        _pageSizeIncrement = loadMorePageSizeIncrement,
        _currentApiPageSizeToRequest =
            initialPageSize, // Start with the base size
        super(CourseInitial()) {
    on<GetCourses>(
        _onGetCourses); // Handler for your existing simple GetCourses
    on<FetchCourses>(_onFetchCourses);
  }

  bool get canCurrentlyLoadMore => _canLoadMoreInternal;

  Future<void> _onGetCourses(GetCourses event, emit) async {
    emit(CourseLoading());
    final res = await courseRepository.getCourses();
    res.fold(
      (l) => emit(CourseError(reason: l.reason)),
      (r) => emit(CourseLoaded(courses: r)),
    );
  }

  Future<void> _onFetchCourses(
      FetchCourses event, Emitter<CourseState> emit) async {
    final int previousItemCount = _loadedCoursesInternal.length;

    if (event.isInitialFetch) {
      log('CourseBloc: Initial fetch or filter refresh. Requesting pageSize: ${event.pageSizeConfig}');
      _currentApiPageSizeToRequest =
          event.pageSizeConfig; // This is the total for the first fetch
      _loadedCoursesInternal = []; // Clear old courses
      _canLoadMoreInternal = true; // Reset ability to load more
      emit(CourseLoading());
    } else {
      // This is a "load more" request
      if (!_canLoadMoreInternal) {
        log('CourseBloc: Cannot load more, returning.');
        // Optionally re-emit current state if UI needs a signal to stop a spinner
        // emit(CourseLoaded(courses: List.from(_loadedCoursesInternal)));
        return;
      }
      // For "load more", event.pageSizeConfig is the *increment* value
      _currentApiPageSizeToRequest += event.pageSizeConfig;
      log('CourseBloc: Load more. New target API pageSize: $_currentApiPageSizeToRequest (previous count: $previousItemCount)');
      // No CourseLoading() emit here to keep existing items visible
    }

    // API call with page=1 (from event) and the calculated _currentApiPageSizeToRequest
    final result = await courseRepository.getPaginatedFilteredCourses(
      page: event
          .page, // Should always be 1 as per your requirement and event setup
      pageSize: _currentApiPageSizeToRequest,
      categoryId: event.categoryId,
      minDuration: event.minDuration,
      maxDuration: event.maxDuration,
      isCertificated: event.isCertificated,
      languageCode: event.languageCode,
    );

    result.fold(
      (failure) {
        log('CourseBloc: Fetch failed. Reason: ${failure.reason}');
        _canLoadMoreInternal = false; // Stop further attempts on error
        // If "load more" failed, revert the optimistic increment of _currentApiPageSizeToRequest
        if (!event.isInitialFetch) {
          _currentApiPageSizeToRequest -= event.pageSizeConfig;
          log('CourseBloc: Reverted _currentApiPageSizeToRequest to $_currentApiPageSizeToRequest due to load more failure.');
        }
        emit(CourseError(reason: failure.reason ?? 'Failed to fetch courses'));
      },
      (newlyFetchedCourses) {
        log('CourseBloc: Successfully fetched ${newlyFetchedCourses.length} courses. Requested pageSize: $_currentApiPageSizeToRequest');
        // Since API returns all items from page 1 up to the new page_size,
        // newlyFetchedCourses IS the complete list.
        _loadedCoursesInternal = newlyFetchedCourses;

        // Determine if more can be loaded.
        if (newlyFetchedCourses.length < _currentApiPageSizeToRequest) {
          // API returned fewer items than requested, so definitely no more.
          _canLoadMoreInternal = false;
          log('CourseBloc: Cannot load more. Fetched count (${newlyFetchedCourses.length}) < requested pageSize ($_currentApiPageSizeToRequest).');
        } else {
          // Fetched exactly the number requested.
          // For "load more" (not initial fetch): if the total count didn't increase, then no more new items.
          if (!event.isInitialFetch &&
              newlyFetchedCourses.length <= previousItemCount) {
            _canLoadMoreInternal = false;
            log('CourseBloc: Cannot load more. Fetched count (${newlyFetchedCourses.length}) not greater than previous count ($previousItemCount) after load more.');
          } else {
            // Otherwise, assume more *might* be available if we increase pageSize again.
            _canLoadMoreInternal = true;
            log('CourseBloc: Can potentially load more.');
          }
        }
        emit(CourseLoaded(courses: List.from(_loadedCoursesInternal)));
      },
    );
  }
}
