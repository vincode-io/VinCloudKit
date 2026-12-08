//
//  VCKTextEdits.swift
//
//
//  Created by Maurice Parker on 12/7/26.
//

import Foundation

/// The edits one side of a three way merge made to the ancestor text, expressed in the ancestor's coordinates.
struct VCKTextEdits {

	/// Character offsets in the changed text that were inserted, keyed by the ancestor gap they were inserted at.
	/// Gap `n` is the position just before ancestor character `n`; gap `ancestor.count` is the end of the text.
	private(set) var insertions = [Int: [Int]]()

	/// Ancestor character offsets that were removed.
	private(set) var removals = Set<Int>()

	/// Ancestor character offsets that were kept, mapped to their offset in the changed text.
	private(set) var retained = [Int: Int]()

	init(ancestor: [Character], changed: [Character]) {
		let diff = changed.difference(from: ancestor)

		var insertedOffsets = Set<Int>()
		for change in diff {
			switch change {
			case .insert(let offset, _, _):
				insertedOffsets.insert(offset)
			case .remove(let offset, _, _):
				removals.insert(offset)
			}
		}

		// Walk both texts together. Removals are consumed before insertions so that a replacement
		// lands after the text it replaced.
		var ancestorOffset = 0
		var changedOffset = 0
		while ancestorOffset < ancestor.count || changedOffset < changed.count {
			if ancestorOffset < ancestor.count && removals.contains(ancestorOffset) {
				ancestorOffset += 1
			} else if changedOffset < changed.count && insertedOffsets.contains(changedOffset) {
				insertions[ancestorOffset, default: []].append(changedOffset)
				changedOffset += 1
			} else {
				retained[ancestorOffset] = changedOffset
				ancestorOffset += 1
				changedOffset += 1
			}
		}
	}

}
