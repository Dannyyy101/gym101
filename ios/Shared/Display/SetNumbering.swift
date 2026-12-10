/// Set numbers of an exercise's set rows, given the side of every row in order (decision 0035).
/// An exercise tracked per side has one row per side and set, e.g. left, right, left, right for
/// two sets; the n-th row of a side belongs to set n. Rows without a side count on their own.
enum SetNumbering {
    /// The number of the set the row at `index` belongs to, counted from 1.
    static func number(at index: Int, sides: [String?]) -> Int {
        sides[...index].filter { $0 == sides[index] }.count
    }

    /// The number of sets: the most rows any side has.
    static func setCount(sides: [String?]) -> Int {
        Dictionary(grouping: sides, by: { $0 }).values.map(\.count).max() ?? 0
    }

    /// The index of the row of set `number` with this side, `nil` if there is none.
    static func index(ofSet number: Int, side: String?, sides: [String?]) -> Int? {
        let matching = sides.indices.filter { sides[$0] == side }
        return matching.indices.contains(number - 1) ? matching[number - 1] : nil
    }

    /// The indices of the rows of the set the row at `index` belongs to, one per side.
    static func indicesOfSet(containing index: Int, sides: [String?]) -> [Int] {
        let setNumber = number(at: index, sides: sides)
        return sides.indices.filter { number(at: $0, sides: sides) == setNumber }
    }

    /// Whether the row at `index` is the last row of its set. The rest after a set is the rest of
    /// its last row; the other rows of the set have none.
    static func isLastRowOfSet(at index: Int, sides: [String?]) -> Bool {
        indicesOfSet(containing: index, sides: sides).last == index
    }

    /// The index of the last row of every side, in the order the sides first appear. Copying
    /// these rows adds a set.
    static func lastIndexOfEachSide(sides: [String?]) -> [Int] {
        var order: [String?] = []
        for side in sides where !order.contains(side) {
            order.append(side)
        }
        return order.compactMap { side in sides.lastIndex { $0 == side } }
    }
}
