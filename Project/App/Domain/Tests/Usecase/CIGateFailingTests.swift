
import Testing

// 머지 게이트 확인용 실패 테스트. merge하지 않는다.
@Suite("머지 게이트 확인")
struct CIGateFailingTests {
    @Test("일부러 실패한다")
    func failsOnPurpose() {
        #expect(Bool(false))
    }
}
