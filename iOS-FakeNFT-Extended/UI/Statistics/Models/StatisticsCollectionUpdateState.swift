enum StatisticsCollectionUpdateState {
    case idle
    case updating(StatisticsCollectionUpdate)
    case success
    case failure(StatisticsCollectionUpdate, Error)
}
