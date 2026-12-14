import SwiftUI

struct VBCardView: View {
let vbGame: VBGame
let vbSeat: VBSeat
var vbIsReadOnly: Bool = false
var vbOnStamp: ((Int, CGPoint) -> Void)?
var vbOnWipe: ((Int) -> Void)?
var vbOnClaim: (([Int]) -> Void)?
@State private var vbTrail: [CGPoint] = []
@State private var vbTouched: Set<Int> = []
@State private var vbStrikeProgress: CGFloat = 0

var vbSize: Int {
return vbGame.vbGridSize
}

var vbClaimable: [[Int]] {
if (vbIsReadOnly == true || vbSeat.vbPlace > 0) {
return []
}
return VBGrid.vbCompletedLines(forSeat: vbSeat, size: vbSize)
}

var vbClaimableCells: Set<Int> {
return Set(vbClaimable.flatMap { vbLine in
vbLine
})
}

var vbGridAspect: CGFloat {
return 1 / VBMetric.vbCellAspect
}

var body: some View {
VStack(spacing: 0) {
vbHeaderStrip
Rectangle()
.fill(VBColor.vbRule)
.frame(height: VBMetric.vbHairline)
GeometryReader { vbProxy in
vbGridBody(forSize: vbProxy.size)
}
.aspectRatio(vbGridAspect, contentMode: .fit)
.padding(VBMetric.vbSpaceM)
}
.padding(.vertical, VBMetric.vbBiteRadius)
.background(VBColor.vbTicket)
.clipShape(VBTicketShape())
}

var vbHeaderStrip: some View {
HStack(spacing: VBMetric.vbSpaceS) {
Text(vbSeat.vbName)
.font(VBFont.vbHeadline)
.textCase(.uppercase)
.foregroundColor(VBColor.vbInk)
.lineLimit(1)
if (vbSeat.vbPlace > 0) {
VBPlaceBadge(vbPlace: vbSeat.vbPlace)
}
Spacer(minLength: VBMetric.vbSpaceS)
Text(vbGame.vbRoomCode)
.font(VBFont.vbMono)
.foregroundColor(VBColor.vbFadedInk)
}
.padding(.horizontal, VBMetric.vbSpaceM)
.padding(.vertical, VBMetric.vbSpaceS)
}

func vbGridBody(forSize: CGSize) -> some View {
let vbSpacing = VBMetric.vbCellSpacing
let vbCellWidth = (forSize.width - vbSpacing * CGFloat(vbSize - 1)) / CGFloat(vbSize)
let vbCellHeight = (forSize.height - vbSpacing * CGFloat(vbSize - 1)) / CGFloat(vbSize)
let vbCellSize = CGSize(width: vbCellWidth, height: vbCellHeight)
return ZStack(alignment: .topLeading) {
ForEach(0..<vbSeat.vbCells.count, id: \.self) { vbCell in
VBCellView(vbText: vbGame.vbPhrase(forSeat: vbSeat, cell: vbCell), vbIsFree: vbSeat.vbCells[vbCell] == VBGrid.vbFreeCell, vbIsStamped: vbSeat.vbStamps.contains(vbCell), vbSpot: vbSeat.vbSpot(forCell: vbCell), vbSeed: vbSeat.vbStampSeed(forCell: vbCell), vbGridSize: vbSize, vbIsPulsing: vbClaimableCells.contains(vbCell), vbIsReadOnly: vbIsReadOnly, vbCellSize: vbCellSize, vbOnTap: { vbSpot in
vbOnStamp?(vbCell, vbSpot)
}, vbOnHold: {
vbOnWipe?(vbCell)
})
.offset(x: CGFloat(vbCell % vbSize) * (vbCellWidth + vbSpacing), y: CGFloat(vbCell / vbSize) * (vbCellHeight + vbSpacing))
}
if (vbSeat.vbClaimedLine.count >= 2) {
vbStrikePath(cellSize: vbCellSize)
.trim(from: 0, to: vbStrikeProgress)
.stroke(VBColor.vbOlive, style: StrokeStyle(lineWidth: VBMetric.vbStrikeWidth, lineCap: .round))
.allowsHitTesting(false)
.onAppear {
if (vbIsReadOnly == true) {
vbStrikeProgress = 1
} else {
withAnimation(VBMotion.vbStrike) {
vbStrikeProgress = 1
}
}
}
}
Path { vbPath in
vbPath.addLines(vbTrail)
}
.stroke(VBColor.vbOliveTrail, style: StrokeStyle(lineWidth: VBMetric.vbTrailWidth, lineCap: .round, lineJoin: .round))
.allowsHitTesting(false)
}
.frame(width: forSize.width, height: forSize.height, alignment: .topLeading)
.contentShape(Rectangle())
.highPriorityGesture(vbClaimDrag(cellSize: vbCellSize), including: vbClaimable.isEmpty ? .subviews : .all)
}

func vbCenter(ofCell: Int, cellSize: CGSize) -> CGPoint {
let vbSpacing = VBMetric.vbCellSpacing
let vbColumn = CGFloat(ofCell % vbSize)
let vbRow = CGFloat(ofCell / vbSize)
return CGPoint(x: vbColumn * (cellSize.width + vbSpacing) + cellSize.width / 2, y: vbRow * (cellSize.height + vbSpacing) + cellSize.height / 2)
}

func vbStrikePath(cellSize: CGSize) -> Path {
var vbPath = Path()
if let vbFirst = vbSeat.vbClaimedLine.first, let vbLast = vbSeat.vbClaimedLine.last {
vbPath.move(to: vbCenter(ofCell: vbFirst, cellSize: cellSize))
vbPath.addLine(to: vbCenter(ofCell: vbLast, cellSize: cellSize))
}
return vbPath
}

func vbCellIndex(at: CGPoint, cellSize: CGSize) -> Int {
let vbSpacing = VBMetric.vbCellSpacing
if (at.x < 0 || at.y < 0) {
return -1
}
let vbColumn = Int(at.x / (cellSize.width + vbSpacing))
let vbRow = Int(at.y / (cellSize.height + vbSpacing))
if (vbColumn >= vbSize || vbRow >= vbSize) {
return -1
}
return vbRow * vbSize + vbColumn
}

func vbCellsAlong(from: CGPoint, to: CGPoint, cellSize: CGSize) -> [Int] {
let vbDistance = hypot(to.x - from.x, to.y - from.y)
let vbSteps = max(Int(vbDistance / VBMetric.vbDragSampleStep), 1)
return (0...vbSteps).map { vbStep in
let vbShare = CGFloat(vbStep) / CGFloat(vbSteps)
let vbPoint = CGPoint(x: from.x + (to.x - from.x) * vbShare, y: from.y + (to.y - from.y) * vbShare)
return vbCellIndex(at: vbPoint, cellSize: cellSize)
}
}

func vbClaimDrag(cellSize: CGSize) -> some Gesture {
DragGesture(minimumDistance: VBMetric.vbDragThreshold, coordinateSpace: .local)
.onChanged { vbValue in
let vbFrom = vbTrail.last ?? vbValue.startLocation
vbTrail.append(vbValue.location)
let vbCells = vbCellsAlong(from: vbFrom, to: vbValue.location, cellSize: cellSize)
vbCells.forEach { vbCell in
if (vbCell >= 0 && vbTouched.contains(vbCell) == false) {
vbTouched.insert(vbCell)
if (vbClaimableCells.contains(vbCell)) {
VBHaptics.vbTick()
}
}
}
}
.onEnded { _ in
let vbHit = vbClaimable.first { vbLine in
vbLine.allSatisfy { vbCell in
vbTouched.contains(vbCell) || vbSeat.vbCells[vbCell] == VBGrid.vbFreeCell
}
}
if let vbLine = vbHit {
vbOnClaim?(vbLine)
} else if (vbTouched.count > 1) {
VBHaptics.vbRefuse()
}
withAnimation(VBMotion.vbFade) {
vbTrail = []
}
vbTouched = []
}
}
}

struct VBCellView: View {
let vbText: String
let vbIsFree: Bool
let vbIsStamped: Bool
let vbSpot: CGPoint
let vbSeed: Int
let vbGridSize: Int
let vbIsPulsing: Bool
let vbIsReadOnly: Bool
let vbCellSize: CGSize
var vbOnTap: ((CGPoint) -> Void)?
var vbOnHold: (() -> Void)?

var body: some View {
ZStack {
Rectangle()
.fill(vbIsFree ? VBColor.vbMustardWash : VBColor.vbTicketShade)
if (vbIsStamped == true) {
VBStampMark(vbSeed: vbSeed, vbDiameter: min(vbCellSize.width, vbCellSize.height) * VBMetric.vbStampCover, vbAnimatesIn: vbIsReadOnly == false)
.offset(x: vbSpot.x * vbCellSize.width, y: vbSpot.y * vbCellSize.height)
}
if (vbIsFree == true) {
VStack(spacing: VBMetric.vbSpaceXS) {
Text(VBEmoji.vbFree)
.font(VBFont.vbSubhead)
Text("card.cell.free")
.font(VBFont.vbMicro)
.tracking(VBMetric.vbLabelTracking)
.foregroundColor(VBColor.vbMustardDeep)
}
} else {
Text(vbText)
.font(VBFont.vbCell(forGrid: vbGridSize))
.foregroundColor(VBColor.vbInk)
.multilineTextAlignment(.center)
.minimumScaleFactor(0.6)
.padding(VBMetric.vbSpaceXS)
}
Rectangle()
.stroke(VBColor.vbRule, lineWidth: VBMetric.vbHairline)
if (vbIsPulsing == true) {
VBPulsingFrame()
}
}
.frame(width: vbCellSize.width, height: vbCellSize.height)
.contentShape(Rectangle())
.onTapGesture(count: 1, coordinateSpace: .local) { vbLocation in
if (vbIsReadOnly == false && vbIsFree == false) {
let vbNormalized = CGPoint(x: vbLocation.x / vbCellSize.width - 0.5, y: vbLocation.y / vbCellSize.height - 0.5)
vbOnTap?(vbNormalized)
}
}
.onLongPressGesture(minimumDuration: 0.5) {
if (vbIsReadOnly == false && vbIsStamped == true) {
vbOnHold?()
}
}
.allowsHitTesting(vbIsReadOnly == false)
}
}
