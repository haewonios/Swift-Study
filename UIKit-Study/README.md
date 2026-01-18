# Sticky Header & PageViewController Implementation

이 프로젝트는 **UIKit**을 사용하여 상단 탭바와 연동된 페이징 뷰, 그리고 스크롤에 반응하는 **Sticky Header** 기능을 구현한 예제입니다.

## 📱 주요 기능

### 1. Custom Tab Bar & PageViewController 연동
- 상단에 커스텀 탭 버튼과 인디케이터(Underline)를 배치했습니다.
- **UIPageViewController**를 사용하여 `transitionStyle: .scroll`로 자연스러운 좌우 스와이프 전환을 지원합니다.
- **양방향 동기화**: 
  - 탭 버튼 클릭 시 → 해당 페이지로 애니메이션 이동 및 인디케이터 이동.
  - 제스처로 페이지 스와이프 시 → 인디케이터가 실시간으로 따라 움직임 (`scrollViewDidScroll`).

### 2. Sticky Tab Bar & Hiding Navigation Bar
- 스크롤 시 **네비게이션 바가 위로 이동하여 사라지고**, **탭 바(메뉴)가 화면 상단(Safe Area)에 고정되는** 효과를 구현했습니다.
- 네비게이션 바의 높이가 줄어드는 것이 아니라, Y축 위치(Translation)를 이동시켜 시각적으로 숨김 처리합니다.
- 시스템 네비게이션 바 대신 `UIView`로 커스텀 헤더를 제작하여 제어권을 확보했습니다.
- **ScrollDelegate 패턴**: 자식 뷰 컨트롤러(`AViewController`)의 스크롤 이벤트를 부모(`ViewController`)로 전달하여 헤더 위치를 제어합니다.

---

## 🛠 주요 로직 설명

### 1. 화면 구조 (Layout)
- **전체 구조**: `UIPageViewController`가 화면 전체(`edges`)를 차지하고, 그 위에 **헤더(Status Bar 배경 + 네비게이션 바 + 탭 바)**가 덮어씌워진 형태입니다.
- **컨텐츠 영역 확보**: 헤더가 컨텐츠를 가리지 않도록 자식 뷰(`AViewController`)의 `ScrollView`에 `contentInset`과 `contentOffset`을 헤더 높이만큼(약 140pt) 설정했습니다.

### 2. 스크롤 연동 로직 (ScrollDelegate)
**Protocol 정의**
```swift
protocol ScrollDelegate: AnyObject {
    func didScroll(_ scrollView: UIScrollView)
}
```

**자식 뷰 (AViewController)**
- 내부 `UIScrollViewDelegate`의 `scrollViewDidScroll`에서 델리게이트 메서드를 호출하여 스크롤 정보를 부모에게 실시간 전달합니다.

**부모 뷰 (ViewController)**
- `didScroll` 메서드에서 스크롤 변화량(`diff`)을 계산합니다.
- **Constraints 업데이트**: 스크롤을 내리면 네비게이션 바의 Top Constraint를 최대 `-navHeight`까지 줄여 네비게이션 바를 숨깁니다.
- 탭 바(`menuContainerView`)는 네비게이션 바 바로 아래 붙어있으므로, 네비게이션 바가 올라감에 따라 자연스럽게 따라 올라가다가 SafeArea 상단에 멈추게 됩니다.

```swift
// ViewController.swift 로직 예시
let newConstant = max(-navHeight, min(0, -scrollDiff))
customNavBarTopConstraint?.update(offset: newConstant)
```

### 3. 인디케이터 애니메이션
- `UIPageViewController` 내부의 `UIScrollView`를 찾아 `delegate`를 연결했습니다.
- 페이지 스크롤 비율(`scrollRatio`)을 계산하여 인디케이터의 `leading` 제약조건을 실시간으로 업데이트함으로써, 손가락 움직임에 붙어다니는 쫀득한 애니메이션을 구현했습니다.

