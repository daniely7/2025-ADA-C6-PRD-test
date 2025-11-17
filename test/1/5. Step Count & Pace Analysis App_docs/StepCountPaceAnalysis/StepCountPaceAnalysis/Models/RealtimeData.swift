import Foundation

/// 실시간으로 측정되는 센서 데이터를 담는 구조체
/// 매번 걸음이 감지될 때마다 새로운 데이터 포인트를 생성
struct RealtimeData {
    let timestamp: Date // 측정 시점
    let stepCount: Int // 현재까지 걸음수
    let currentSpeed: Double // 현재 속도, km/h
    let strideLength: Double // 현재 보폭, cm
    let isValid: Bool // 센서 데이터 유효성
    
    init(timestamp: Date = Date(), stepCount: Int, currentSpeed: Double, strideLength: Double, isValid: Bool = true) {
        self.timestamp = timestamp
        self.stepCount = stepCount
        self.currentSpeed = currentSpeed
        self.strideLength = strideLength
        self.isValid = isValid
    }
    
    /// 세션 시작 시간 기준 상대적 경과 시간 계산
    func elapsedTime(from startTime: Date) -> TimeInterval {
        return timestamp.timeIntervalSince(startTime)
    }
    
    /// 그래프 표시용 포맷된 시간 문자열
    var formattedElapsedTime: String {
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.minute, .second]
        formatter.unitsStyle = .positional
        formatter.zeroFormattingBehavior = .pad
        return formatter.string(from: timestamp.timeIntervalSinceNow * -1) ?? "00:00"
    }
    
    /// DataPoint로 변환 (영구 저장용)
    func toDataPoint() -> DataPoint {
        return DataPoint(
            timestamp: timestamp,
            stepCount: stepCount,
            speed: currentSpeed,
            stride: strideLength
        )
    }
}

// MARK: - JSON 직렬화를 위한 Codable 지원
extension RealtimeData: Codable {
    enum CodingKeys: String, CodingKey {
        case timestamp, stepCount, currentSpeed, strideLength, isValid
    }
}

// MARK: - 배열을 JSON Data로 변환하는 유틸리티
extension Array where Element == RealtimeData {
    /// RealtimeData 배열을 JSON Data로 변환
    func toJSONData() -> Data? {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        return try? encoder.encode(self)
    }
    
    /// JSON Data에서 RealtimeData 배열로 변환
    static func fromJSONData(_ data: Data) -> [RealtimeData]? {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try? decoder.decode([RealtimeData].self, from: data)
    }
}