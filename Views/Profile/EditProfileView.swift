import SwiftUI
import PhotosUI

struct EditProfileView: View {
    @Environment(\.presentationMode) var presentationMode
    @State private var displayName: String = ""
    @State private var age: String = ""
    @State private var gender: String = "male" // Default
    @State private var phoneNumber: String = ""
    @State private var isLoading = false
    
    // Image Selection
    @State private var selectedItem: PhotosPickerItem? = nil
    @State private var selectedImageData: Data? = nil
    @State private var profilePictureURL: String? = nil
    @State private var avatarColor: Color = .ejLimeGreen
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Public Profile").font(.caption)) {
                    // Avatar/Photo Placeholder
                    HStack {
                        Spacer()
                        VStack {
                            ZStack {
                                if let selectedImageData, let uiImage = UIImage(data: selectedImageData) {
                                    Image(uiImage: uiImage)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 100, height: 100)
                                        .clipShape(Circle())
                                } else if let profilePictureURL, let url = URL(string: profilePictureURL) {
                                    AsyncImage(url: url) { phase in
                                        switch phase {
                                        case .empty:
                                            ProgressView()
                                        case .success(let image):
                                            image.resizable()
                                                 .scaledToFill()
                                        case .failure:
                                            Image(systemName: "person.fill")
                                        @unknown default:
                                            EmptyView()
                                        }
                                    }
                                    .frame(width: 100, height: 100)
                                    .clipShape(Circle())
                                } else {
                                    Circle()
                                        .fill(avatarColor.opacity(0.2))
                                        .frame(width: 100, height: 100)
                                    
                                    Text(String(displayName.prefix(1)).uppercased())
                                        .font(.system(size: 40, weight: .bold))
                                        .foregroundColor(.ejDarkerGreen)
                                }
                                
                                PhotosPicker(selection: $selectedItem,
                                            matching: .images,
                                            photoLibrary: .shared()) {
                                    Image(systemName: "camera.fill")
                                        .foregroundColor(.white)
                                        .padding(8)
                                        .background(Color.ejDarkerGreen)
                                        .clipShape(Circle())
                                }
                                .offset(x: 35, y: 35)
                            }
                            
                            Text("Tap camera to change")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        Spacer()
                    }
                    .padding(.vertical, 10)
                    .listRowBackground(Color.clear)
                    .onChange(of: selectedItem) { newItem in
                        Task {
                            if let data = try? await newItem?.loadTransferable(type: Data.self) {
                                selectedImageData = data
                            }
                        }
                    }

                    
                    TextField("Name", text: $displayName)
                        .textContentType(.name)
                    
                    TextField("Age", text: $age)
                        .keyboardType(.numberPad)
                    
                    Picker("Gender", selection: $gender) {
                        Text("Male").tag("male")
                        Text("Female").tag("female")
                        Text("Other").tag("other")
                    }
                }
                
                Section(header: Text("Private Details")) {
                    TextField("Phone Number", text: $phoneNumber)
                        .keyboardType(.phonePad)
                        .textContentType(.telephoneNumber)
                }
            }
            .navigationBarTitle("Edit Profile", displayMode: .inline)
            .navigationBarItems(
                leading: Button("Cancel") {
                    presentationMode.wrappedValue.dismiss()
                },
                trailing: Button(action: saveProfile) {
                    if isLoading {
                        ProgressView()
                    } else {
                        Text("Save").fontWeight(.bold)
                    }
                }
                .disabled(displayName.isEmpty || isLoading)
            )
            .onAppear(perform: loadData)
        }
    }
    
    // MARK: - Actions
    

    
    private func loadData() {
        if let profile = UserManager.shared.currentUserProfile {
            displayName = profile.displayName
            age = "\(profile.age)"
            gender = profile.gender
            phoneNumber = profile.phoneNumber
            profilePictureURL = profile.profilePictureURL
        } else {
            // Try to load basic Auth info if profile missing
            displayName = UserManager.shared.currentUserId
        }
    }
    
    private func saveProfile() {
        isLoading = true
        
        let ageInt = Int(age) ?? 18
        
        // 1. Check if we need to upload an image
        if let imageData = selectedImageData, let uiImage = UIImage(data: imageData) {
            StorageManager.shared.uploadProfilePicture(image: uiImage, userId: UserManager.shared.currentUserId) { result in
                switch result {
                case .success(let url):
                    self.saveProfileData(ageInt: ageInt, imageURL: url)
                case .failure(let error):
                    print("Upload failed: \(error)")
                    // Save anyway without updating image, or show error
                    self.saveProfileData(ageInt: ageInt, imageURL: self.profilePictureURL)
                }
            }
        } else {
            // No new image, save existing URL
            saveProfileData(ageInt: ageInt, imageURL: profilePictureURL)
        }
    }
    
    private func saveProfileData(ageInt: Int, imageURL: String?) {
        let updatedProfile = UserProfile(
            id: UserManager.shared.currentUserId,
            displayName: displayName,
            age: ageInt,
            gender: gender,
            phoneNumber: phoneNumber,
            profilePictureURL: imageURL,
            isPro: UserManager.shared.currentUserProfile?.isPro ?? false,
            blockedUsers: UserManager.shared.currentUserProfile?.blockedUsers ?? []
        )
        
        // Save
        UserManager.shared.saveUserProfile(updatedProfile)
        
        DispatchQueue.main.async {
            isLoading = false
            presentationMode.wrappedValue.dismiss()
        }
    }
}
