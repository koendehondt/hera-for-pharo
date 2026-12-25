Class {
	#name : 'HeraToolbar',
	#superclass : 'SpPresenter',
	#category : 'Hera-UI-Feature Browser',
	#package : 'Hera-UI',
	#tag : 'Feature Browser'
}

{ #category : 'accessing' }
HeraToolbar >> addButton: aButton [

	aButton addStyle: 'small'.
	self layout add: aButton expand: false
]

{ #category : 'accessing' }
HeraToolbar >> addSpacer [

	| spacer |
	spacer := (self instantiate: HeraSpacer)
		addStyle: 'buttonSpacer';
		yourself.
	self layout add: spacer expand: false
]

{ #category : 'accessing' }
HeraToolbar >> beAlignedAtEnd [

	self layout hAlignEnd
]

{ #category : 'layout' }
HeraToolbar >> defaultLayout [

	^ SpBoxLayout newLeftToRight
		spacing: 10;
		yourself
]

{ #category : 'hera - api' }
HeraToolbar >> heraPresenterAt: aPresenterName ifAbsent: absentBlock [

	^ self layout children
		detect: [ :button | button help = aPresenterName ]
		ifNone: absentBlock
]

{ #category : 'initialization' }
HeraToolbar >> initializePresenters [

	"Do nothing. My subpresenters are added later."
]
