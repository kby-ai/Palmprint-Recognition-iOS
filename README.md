<p align="center">
  <a href="https://play.google.com/store/apps/dev?id=7086930298279250852" target="_blank">
    <img alt="" src="https://github-production-user-asset-6210df.s3.amazonaws.com/125717930/246971879-8ce757c3-90dc-438d-807f-3f3d29ddc064.png" width=500/>
  </a>  
</p>

### Our facial recognition algorithm is globally top-ranked by NIST in the FRVT 1:1 leaderboards. <span><img src="https://github.com/kby-ai/.github/assets/125717930/bcf351c5-8b7a-496e-a8f9-c236eb8ad59e" alt="badge" width="36" height="20"></span>  
[Latest NIST FRVT evaluation report 2024-12-20](https://pages.nist.gov/frvt/html/frvt11.html)  

![FRVT Sheet](https://github.com/user-attachments/assets/16b4cee2-3a91-453f-94e0-9e81262393d7)

#### 🆔 ID Document Liveness Detection - Linux - [Here](https://web.kby-ai.com)  <span><img src="https://github.com/kby-ai/.github/assets/125717930/bcf351c5-8b7a-496e-a8f9-c236eb8ad59e" alt="badge" width="36" height="20"></span>
#### 🤗 Hugging Face - [Here](https://huggingface.co/kby-ai)
#### 📚 Product & Resources - [Here](https://github.com/kby-ai/Product)
#### 🛟 Help Center - [Here](https://docs.kby-ai.com)
#### 💼 KYC Verification Demo - [Here](https://github.com/kby-ai/KYC-Verification-Demo-Android)
#### 🙋‍♀️ Docker Hub - [Here](https://hub.docker.com/r/kbyai/palmprint-recognition)

# Palmprint-Recognition-iOS

## Overview

Touchless palmprint recognition is an advanced biometric technology that enables accurate, reliable, and contactless identity verification for `eKYC` and digital onboarding processes.</br>
We have developed a native `iOS` palmprint recognition `SDK` using advanced techniques, including `hand landmark detection`, `edge detection`, `2D Gabor filtering`, and `biometric feature extraction`.</br>
Additionally, we have trained a dedicated `palm vein recognition` model to further expand our biometric recognition capabilities.</br>
`KBY-AI`'s palm recognition(`palm-print/palm-vein`) demo app consists of 2 kinds of part: `ROI` extraction and plam feature matching algorithm.</br>
### ◾PalmRecognitionSDK Product List
  | No.      | Repository | SDK Details | Status |
  |------------------|------------------|------------------|------------------|
  | 1        | [Palmprint Recognition - Linux](https://github.com/kby-ai/Palmprint-Recognition-Linux)    | Palmprint Comparison Linux SDK | Available |
  | 2        | [Palmprint Recognition - Docker](https://hub.docker.com/r/kbyai/palmprint-recognition)    | Palmprint Comparison Docker Image | Available |
  | 3        | [Palmvein Recognition - Linux](https://github.com/kby-ai/Palmvein-Recognition-Docker)    | Palmvein Comparison Linux SDK | Available |
  | 4        | [Palmprint Recognition - Android](https://github.com/kby-ai/Palmprint-Recognition-Android)    | Palmprint Comparison Android SDK | Available |
  | ➡️        | <b>[Palmprint Recognition - iOS](https://github.com/kby-ai/Palmprint-Recognition-iOS)</b>    | <b>Palmprint Comparison iOS SDK </b>| <b>Available</b> |
  | 6        | [Palmvein Recognition - Docker](https://hub.docker.com/r/kbyai/palmvein-recognition)    | Palmvein Comparison Docker Image | Available |

> To get more products, please visit products [here](https://github.com/kby-ai):<br/>
> In this repository, we have integrated `KBY-AI`’s advanced `palmprint ROI extraction` and `palmprint feature matching` technologies into a native `iOS` application, enabling seamless and accurate biometric recognition.</br>

## Performance Video

You can visit our YouTube video [here](https://www.youtube.com/watch?v=Z8mIbdopAjc) to see how well our demo app works.</br>
[![Palm Recognition Android](https://img.youtube.com/vi/Z8mIbdopAjc/0.jpg)](https://www.youtube.com/watch?v=Z8mIbdopAjc)

## Screenshots
<p float="left">
  <img src="https://github.com/user-attachments/assets/976b144e-78e9-4544-b8ab-f293ae29ff6e" width=200/>
  <img src="https://github.com/user-attachments/assets/82e6af88-396f-428b-ba01-aa08e8aa8c1f" width=200/>
  <img src="https://github.com/user-attachments/assets/b9cc0535-aae8-46e2-82c3-6a82382fc0e6" width=200/>
  <img src="https://github.com/user-attachments/assets/33a15cd2-5055-4ddd-ba93-dac18a9de541" width=200/>
</p>

## Run the demo

1. Open `PalmDemo.xcodeproj` in Xcode.
2. Select your team in Signing & Capabilities.
3. Select an iPhone and run. (Try to build this repo by linking real iphone, not simulator.)</br>

## SDK License
The `SDK` requires a license key for each `bundle ID`. The license of the demo is in `PalmDemo/MainViewController.swift` and works only with the `bundle ID` of the demo.
- The code below shows how to use the license: https://github.com/kby-ai/Palmprint-Recognition-iOS/blob/4d651c5cef061f1ea473c10268b73e900b8ce024/PalmDemo/MainViewController.swift#L10-L16
- To request a license, please contact us:</br>
🧙`Email:` contact@kby-ai.com</br>
🧙`Telegram:` [@kbyaisupport](https://t.me/kbyaisupport)</br>
🧙`WhatsApp:` [+1 (334) 840-2323](https://wa.me/+13348402323)</br>
🧙`Discord:` [KBY-AI Community](https://discord.gg/dRQgmnEDR)</br>


## About SDK

### Set up

1. Copy `palmsdk.framework` to the root folder of your project.
2. Add it in Xcode: target > General > Frameworks, Libraries, and Embedded Content.
3. Select "Embed & Sign".

A bridging header is not needed. Use `import palmsdk`.

### Initializing the SDK

```swift
var ret = PalmSDK.setActivation("...")
if ret == SDK_SUCCESS.rawValue { ret = PalmSDK.initSDK() }
```

| Code | Name | Meaning |
| --- | --- | --- |
| 0 | `SDK_SUCCESS` | Success |
| -1 | `SDK_LICENSE_KEY_ERROR` | Invalid license |
| -2 | `SDK_LICENSE_APPID_ERROR` | The license is for another bundle ID |
| -3 | `SDK_LICENSE_EXPIRED` | License expired |
| -4 | `SDK_NO_ACTIVATED` | `initSDK` was called without activation |
| -5 | `SDK_INIT_ERROR` | The models could not be loaded |

### Palm detection

```swift
let palm = PalmSDK.palmDetection(image)                    // UIImage
let palm = PalmSDK.palmDetection(pixelBuffer: frame)       // upright BGRA camera frame
```

Returns a `PalmResult` with `confidence`, `landmarks` and the palm image `roi`, or `nil` if there is
no usable palm. Do not mirror the images. Call the functions on a background thread.

The detector can also report a palm on a plain colored surface. Check first that the image shows a
hand, as `HandDetector.swift` does.

### Create templates

```swift
let template = PalmSDK.templateExtraction(palm)            // Data, 512 bytes
```

### Calculate similarity

```swift
let similarity = PalmSDK.similarityCalculation(template1, template2: template2)
let samePalm = similarity > PalmSDK.matchThreshold         // 0.65
```

Left and right hands are different palms.
