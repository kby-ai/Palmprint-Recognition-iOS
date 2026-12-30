//
//  palmsdk_api.h
//  palmsdk
//
//  Palm print recognition. iOS version of com.kbyai.palmsdk.PalmSDK.
//
#import <CoreVideo/CoreVideo.h>
#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

enum SDK_ERROR
{
    SDK_SUCCESS = 0,
    SDK_LICENSE_KEY_ERROR = -1,
    SDK_LICENSE_APPID_ERROR = -2,
    SDK_LICENSE_EXPIRED = -3,
    SDK_NO_ACTIVATED = -4,
    SDK_INIT_ERROR = -5,
};

/// A palm found by PalmSDK. Pass it to +[PalmSDK templateExtraction:].
@interface PalmResult : NSObject

/// Detection confidence from 0.65 to 1.
@property (nonatomic, readonly) float confidence;

/// Eight landmarks as CGPoint values, in pixels of the upright image.
@property (nonatomic, readonly) NSArray<NSValue*>* landmarks;

/// Aligned palm (288 x 288).
@property (nonatomic, readonly) UIImage* roi;

- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;

@end

/// Call setActivation: and then initSDK once. The other functions may be called from any
/// thread, but not from the main thread because they are slow.
@interface PalmSDK : NSObject

/// Two templates with a higher similarity belong to the same palm (0.65).
@property (class, nonatomic, readonly) float matchThreshold;

/// Activate the SDK with a license for the bundle identifier of this app.
/// Returns SDK_SUCCESS or one of the SDK_LICENSE_ errors.
+(int) setActivation: (NSString*) license;

/// Load the models. Returns SDK_NO_ACTIVATED without a successful activation.
+(int) initSDK;

/// Find the palm in a color image. The orientation of the UIImage is applied. Do not mirror
/// the image. Returns nil if there is no usable palm, or if the SDK is not initialized.
+(nullable PalmResult*) palmDetection: (UIImage*) image;

/// The same for a camera frame. The frame must be upright, not mirrored, and in the format
/// kCVPixelFormatType_32BGRA.
+(nullable PalmResult*) palmDetectionWithPixelBuffer: (CVPixelBufferRef) pixelBuffer
    NS_SWIFT_NAME(palmDetection(pixelBuffer:));

/// Template (512 bytes) of a detected palm, or nil after an error.
+(nullable NSData*) templateExtraction: (PalmResult*) palm;

/// Similarity of two templates from 0 to 1. See matchThreshold.
+(float) similarityCalculation: (NSData*) template1 template2: (NSData*) template2;

@end

NS_ASSUME_NONNULL_END
