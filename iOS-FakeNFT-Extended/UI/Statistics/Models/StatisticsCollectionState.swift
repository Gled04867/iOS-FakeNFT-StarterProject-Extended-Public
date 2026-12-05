enum StatisticsCollectionState {
    case loading
    case loaded([Nft])
    case failed(Error)
}
