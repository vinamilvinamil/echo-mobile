/// Một use case = một thao tác nghiệp vụ. Presentation chỉ gọi use case, không gọi repository trực tiếp.
abstract class UseCase<Output, Input> {
  const UseCase();
  Future<Output> call(Input input);
}

class NoParams {
  const NoParams();
}
