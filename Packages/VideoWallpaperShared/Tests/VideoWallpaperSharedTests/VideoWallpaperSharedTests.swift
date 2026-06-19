import Testing
@testable import VideoWallpaperShared

@Test func posterBoardHashFileNameMatchesNuggetPattern() {
    #expect(HashFileNaming.hashFileName(for: "com.apple.PosterBoard") == "NuggetPosterBoardHash")
    #expect(CompanionConstants.posterBoardHashFileName == "NuggetPosterBoardHash")
}

@Test func containerUUIDParsesStandardPath() {
    let uuid = "A1B2C3D4-E5F6-7890-ABCD-EF1234567890"
    let path = "/private/var/mobile/Containers/Data/Application/\(uuid)"
    #expect(ContainerPathParsing.containerUUID(from: path) == uuid)
}

@Test func containerUUIDReturnsNilForInvalidPath() {
    #expect(ContainerPathParsing.containerUUID(from: "/var/containers/Bundle/Application/UUID") == nil)
    #expect(ContainerPathParsing.containerUUID(from: "") == nil)
}
