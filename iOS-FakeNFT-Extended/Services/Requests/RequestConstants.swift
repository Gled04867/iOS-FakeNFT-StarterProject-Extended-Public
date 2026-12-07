import Foundation
<<<<<<< HEAD
enum RequestConstants {
    static let baseURL = "https://d5dn3j2ouj72b0ejucbl.apigw.yandexcloud.net"
#warning("insert your token here")
=======

enum RequestConstants {
    static let baseURL = "https://d5dn3j2ouj72b0ejucbl.apigw.yandexcloud.net"
>>>>>>> e51f9c1fcb5e7b6290fb927a5a367a3667febe61
    static let token = ProcessInfo.processInfo.environment["FAKENFT_API_TOKEN"] ?? ""
}
