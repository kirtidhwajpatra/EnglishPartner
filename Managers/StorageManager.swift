import Foundation
import UIKit
import FirebaseStorage
import FirebaseAuth

class StorageManager {
    static let shared = StorageManager()
    private let storage = Storage.storage().reference()
    
    enum StorageError: Error {
        case failedToCompressImage
        case failedToGetData
    }
    
    /// Uploads a profile picture and returns the download URL
    func uploadProfilePicture(image: UIImage, userId: String, completion: @escaping (Result<String, Error>) -> Void) {
        // limit image resolution
        let resizedImage = resizeImage(image: image, targetSize: CGSize(width: 500, height: 500))
        
        guard let imageData = resizedImage.jpegData(compressionQuality: 0.7) else {
            completion(.failure(StorageError.failedToCompressImage))
            return
        }
        
        let path = "profile_pictures/\(userId).jpg"
        let ref = storage.child(path)
        
        let metadata = StorageMetadata()
        metadata.contentType = "image/jpeg"
        
        ref.putData(imageData, metadata: metadata) { _, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            ref.downloadURL { url, error in
                if let error = error {
                    completion(.failure(error))
                    return
                }
                
                guard let urlString = url?.absoluteString else {
                    completion(.failure(StorageError.failedToGetData))
                    return
                }
                
                completion(.success(urlString))
            }
        }
    }
    
    private func resizeImage(image: UIImage, targetSize: CGSize) -> UIImage {
        let size = image.size
        
        let widthRatio  = targetSize.width  / size.width
        let heightRatio = targetSize.height / size.height
        
        // Figure out what our orientation is, and use that to form the rectangle
        var newSize: CGSize
        if(widthRatio > heightRatio) {
            newSize = CGSize(width: size.width * heightRatio, height: size.height * heightRatio)
        } else {
            newSize = CGSize(width: size.width * widthRatio,  height: size.height * widthRatio)
        }
        
        // This is the rect that we've calculated out and this is what is actually used below
        let rect = CGRect(x: 0, y: 0, width: newSize.width, height: newSize.height)
        
        // Actually do the resizing to the rect using the ImageContext stuff
        UIGraphicsBeginImageContextWithOptions(newSize, false, 1.0)
        image.draw(in: rect)
        let newImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        
        return newImage ?? image
    }
}
