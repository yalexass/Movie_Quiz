import Foundation

struct MoviesAPIResponse: Decodable {
    let success: Bool
    let errorMessage: String?
    let items: [MostPopularMovie]?
}

struct MostPopularMovie: Decodable {
    let title: String
    let rating: String
    let imageURL: URL

    var resizedImageURL: URL {
        let urlString = imageURL.absoluteString
        let imageURLString = urlString.components(separatedBy: "._")[0] + "._V0_UX600_.jpg"

        guard let resizedURL = URL(string: imageURLString) else {
            return imageURL
        }

        return resizedURL
    }

    private enum CodingKeys: String, CodingKey {
        case title = "fullTitle"
        case rating = "imDbRating"
        case imageURL = "image"
    }
}
