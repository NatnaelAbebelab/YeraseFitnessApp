import 'package:http_interceptor/http_interceptor.dart';
import 'interceptors.dart';

final client = InterceptedClient.build(
  interceptors: [
    AuthInterceptor(),
  ],
  retryPolicy: AuthRetryPolicy(),
);
