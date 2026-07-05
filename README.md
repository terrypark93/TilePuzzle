# TilePuzzle

[terrypark93/TilePuzzle](https://github.com/terrypark93/TilePuzzle)

A small Delphi/VCL sliding tile puzzle demo. The project includes the original GDI puzzle component and a Delphi 12 friendly Skia-based version.

![TilePuzzle screenshot](docs/screenshot.jpg)

## Components

- `TSebiPuzzle`: original GDI-based puzzle component.
- `TSebiPuzzleSkia`: Skia-based puzzle component for the Delphi 12 port.

The demo application creates `TSebiPuzzleSkia` dynamically at runtime, so the form can be opened in the IDE without installing the custom component first.

## Requirements

- Delphi 12 or newer
- VCL
- Skia support included with modern RAD Studio / Delphi

## Build

Open `Sebi_Puzzle.dproj` in Delphi 12 and build the project.

The default demo image is loaded from:

```text
Resources\puppy.jpg
```

## Notes

The skin images used by this demo are copyrighted by [NCSOFT](https://www.nc.com). They are included only as legacy/demo assets from the original sample.

---

# TilePuzzle (Korean)

[terrypark93/TilePuzzle](https://github.com/terrypark93/TilePuzzle)

Delphi/VCL로 만든 작은 슬라이딩 타일 퍼즐 데모입니다. 원래의 GDI 기반 퍼즐 컴포넌트와 Delphi 12에 맞춘 Skia 기반 버전을 함께 포함합니다.

![TilePuzzle screenshot](docs/screenshot.jpg)

## 컴포넌트

- `TSebiPuzzle`: 기존 GDI 기반 퍼즐 컴포넌트입니다.
- `TSebiPuzzleSkia`: Delphi 12 포팅을 위해 만든 Skia 기반 퍼즐 컴포넌트입니다.

데모 애플리케이션은 `TSebiPuzzleSkia`를 런타임에 동적으로 생성합니다. 따라서 커스텀 컴포넌트를 IDE에 먼저 설치하지 않아도 폼을 열 수 있습니다.

## 필요 환경

- Delphi 12 이상
- VCL
- 최신 RAD Studio / Delphi에 포함된 Skia 지원

## 빌드

Delphi 12에서 `Sebi_Puzzle.dproj`를 열고 빌드하면 됩니다.

기본 데모 이미지는 아래 파일에서 로드합니다.

```text
Resources\puppy.jpg
```

## 참고

이 데모에서 스킨으로 사용된 이미지는 [NCSOFT](https://www.nc.com)에 저작권이 있습니다. 해당 이미지는 원본 샘플에서 이어진 레거시/데모 자산으로만 포함되어 있습니다.
