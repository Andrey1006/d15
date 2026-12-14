import Foundation

struct VBGrid {
static let vbFreeCell = -1
static let vbSizes = [3, 4, 5]

static func vbCellCount(forSize: Int) -> Int {
return forSize * forSize
}

static func vbPhrasesNeeded(forSize: Int) -> Int {
if (vbFreeIndex(forSize: forSize) >= 0) {
return forSize * forSize - 1
}
return forSize * forSize
}

static func vbFreeIndex(forSize: Int) -> Int {
if (forSize == 5) {
return 12
}
return -1
}

static func vbLines(forSize: Int) -> [[Int]] {
let vbRange = Array(0..<forSize)
let vbRows = vbRange.map { vbRow in
vbRange.map { vbColumn in
vbRow * forSize + vbColumn
}
}
let vbColumns = vbRange.map { vbColumn in
vbRange.map { vbRow in
vbRow * forSize + vbColumn
}
}
let vbDiagonal = vbRange.map { vbStep in
vbStep * forSize + vbStep
}
let vbAntiDiagonal = vbRange.map { vbStep in
vbStep * forSize + (forSize - 1 - vbStep)
}
return vbRows + vbColumns + [vbDiagonal, vbAntiDiagonal]
}

static func vbIsCovered(cell: Int, seat: VBSeat) -> Bool {
if (cell < 0 || cell >= seat.vbCells.count) {
return false
}
return seat.vbCells[cell] == vbFreeCell || seat.vbStamps.contains(cell)
}

static func vbCompletedLines(forSeat: VBSeat, size: Int) -> [[Int]] {
return vbLines(forSize: size).filter { vbLine in
vbLine.allSatisfy { vbCell in
vbIsCovered(cell: vbCell, seat: forSeat)
}
}
}

static func vbCellsMissingInBestLine(forSeat: VBSeat, size: Int) -> Int {
let vbMissing = vbLines(forSize: size).map { vbLine in
vbLine.filter { vbCell in
vbIsCovered(cell: vbCell, seat: forSeat) == false
}.count
}
return vbMissing.min() ?? size
}
}
