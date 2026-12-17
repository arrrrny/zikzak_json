import 'dart:ffi';

import 'package:test/test.dart';
import 'package:zikzak_json/src/vendor/simdjson_dart/src/bindings.dart';

void main() {
  test('every native symbol resolves from the loaded shim', () {
    // Native.addressOf forces the dynamic lookup without invoking the
    // function, so the whole C ABI surface is checked in one place.
    expect(
      Native.addressOf<
        NativeFunction<Void Function(Pointer<Uint8>, Uint64, Pointer<SjResult>)>
      >(sjParse),
      isNot(nullptr),
    );
    expect(
      Native.addressOf<
        NativeFunction<Void Function(Pointer<Uint8>, Uint64, Pointer<SjResult>)>
      >(sjParseNdjson),
      isNot(nullptr),
    );
    expect(
      Native.addressOf<NativeFunction<Pointer<Uint8> Function(Uint64)>>(
        sjAlloc,
      ),
      isNot(nullptr),
    );
    expect(
      Native.addressOf<NativeFunction<Void Function(Pointer<Uint8>)>>(sjFree),
      isNot(nullptr),
    );
    expect(
      Native.addressOf<NativeFunction<Void Function(Bool)>>(sjCountAllocations),
      isNot(nullptr),
    );
    expect(
      Native.addressOf<NativeFunction<Int64 Function()>>(sjLiveAllocations),
      isNot(nullptr),
    );
    expect(
      Native.addressOf<NativeFunction<Uint64 Function()>>(sjPeakBytes),
      isNot(nullptr),
    );
    expect(
      Native.addressOf<NativeFunction<Void Function()>>(sjResetPeakBytes),
      isNot(nullptr),
    );
    expect(
      Native.addressOf<
        NativeFunction<
          Pointer<Void> Function(Pointer<Uint8>, Uint64, Pointer<SjResult>)
        >
      >(sjOpen),
      isNot(nullptr),
    );
    expect(
      Native.addressOf<
        NativeFunction<
          Pointer<Void> Function(Pointer<Uint8>, Uint64, Pointer<SjResult>)
        >
      >(sjOpenFile),
      isNot(nullptr),
    );
    expect(
      Native.addressOf<
        NativeFunction<
          Void Function(
            Pointer<Void>,
            Pointer<Uint8>,
            Uint64,
            Pointer<SjResult>,
          )
        >
      >(sjAt),
      isNot(nullptr),
    );
    expect(
      Native.addressOf<
        NativeFunction<
          Void Function(
            Pointer<Void>,
            Pointer<Uint8>,
            Uint64,
            Pointer<SjResult>,
          )
        >
      >(sjAtMany),
      isNot(nullptr),
    );
    expect(
      Native.addressOf<NativeFunction<Void Function(Pointer<Void>)>>(sjClose),
      isNot(nullptr),
    );
  });
}
