import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:bloc_test/bloc_test.dart';

import 'package:marquee/domain/entities/collection.dart';
import 'package:marquee/domain/usecases/collections/create_collection.dart';
import 'package:marquee/domain/usecases/collections/delete_collection.dart';
import 'package:marquee/domain/usecases/collections/get_all_collections.dart';
import 'package:marquee/domain/usecases/collections/update_collection.dart';
import 'package:marquee/features/home/presentation/bloc/home_bloc.dart';
import 'package:marquee/features/home/presentation/bloc/home_event.dart';
import 'package:marquee/features/home/presentation/bloc/home_state.dart';

// Mock use cases
class MockGetAllCollections  extends Mock implements GetAllCollections  {}
class MockCreateCollection   extends Mock implements CreateCollection   {}
class MockUpdateCollection   extends Mock implements UpdateCollection   {}
class MockDeleteCollection   extends Mock implements DeleteCollection   {}

// Sample data
final _sampleCollection = Collection(
  id:          'test-id',
  name:        'Watched',
  color:       const Color(0xFF7B6CF6),
  icon:        '🎬',
  createdAt:   DateTime(2025),
  updatedAt:   DateTime(2025),
);

void main() {
  late MockGetAllCollections  getAll;
  late MockCreateCollection   create;
  late MockUpdateCollection   update;
  late MockDeleteCollection   delete;

  setUp(() {
    getAll = MockGetAllCollections();
    create = MockCreateCollection();
    update = MockUpdateCollection();
    delete = MockDeleteCollection();
  });

  HomeBloc buildBloc() => HomeBloc(
        getAll: getAll,
        create: create,
        update: update,
        delete: delete,
      );

  group('HomeBloc', () {
    test('initial state is HomeState()', () {
      expect(buildBloc().state, const HomeState());
    });

    blocTest<HomeBloc, HomeState>(
      'emits loading then success when HomeStarted fires',
      setUp: () {
        when(() => getAll.watch()).thenAnswer(
          (_) => Stream.value([_sampleCollection]),
        );
      },
      build: buildBloc,
      act:   (b) => b.add(const HomeStarted()),
      expect: () => [
        const HomeState(status: HomeStatus.loading),
        HomeState(
          status:      HomeStatus.success,
          collections: [_sampleCollection],
        ),
      ],
    );

    blocTest<HomeBloc, HomeState>(
      'calls create use case when HomeCreateCollection fires',
      setUp: () {
        when(() => create(_sampleCollection))
            .thenAnswer((_) async => _sampleCollection.id);
        when(() => getAll.watch()).thenAnswer((_) => const Stream.empty());
      },
      build: buildBloc,
      act:   (b) => b.add(HomeCreateCollection(_sampleCollection)),
      verify: (_) {
        verify(() => create(_sampleCollection)).called(1);
      },
    );

    blocTest<HomeBloc, HomeState>(
      'calls delete use case when HomeDeleteCollection fires',
      setUp: () {
        when(() => delete(_sampleCollection.id))
            .thenAnswer((_) async {});
        when(() => getAll.watch()).thenAnswer((_) => const Stream.empty());
      },
      build: buildBloc,
      act:   (b) => b.add(HomeDeleteCollection(_sampleCollection.id)),
      verify: (_) {
        verify(() => delete(_sampleCollection.id)).called(1);
      },
    );
  });
}
