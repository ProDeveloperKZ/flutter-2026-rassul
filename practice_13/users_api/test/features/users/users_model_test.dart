import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/users/users_model.dart';

import '../../fakes/fake_user_repository.dart';

void main() {
  group('UsersModel', () {
    test(
      'load populates items from repository and clears loading and error',
      () async {
        final model = UsersModel(FakeUserRepository());

        await model.load();

        expect(model.items, hasLength(2));
        expect(model.loading, isFalse);
        expect(model.error, isNull);
      },
    );

    test(
      'load sets NoConnectionException error when repository fails',
      () async {
        final model = UsersModel(FakeUserRepository(fail: true));

        await model.load();

        expect(model.error, isA<NoConnectionException>());
        expect(model.loading, isFalse);
      },
    );
  });
}
