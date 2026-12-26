"
I remember the messages for the user, so that tests can check them without opening a dialog.
"
Class {
	#name : 'HeraApplicationForTesting',
	#superclass : 'HeraApplication',
	#instVars : [
		'informedMessages'
	],
	#category : 'Hera-UI-Tests-Test support',
	#package : 'Hera-UI-Tests',
	#tag : 'Test support'
}

{ #category : 'ui' }
HeraApplicationForTesting >> inform: aString [
	"Remember the message instead of showing it."

	self informedMessages add: aString
]

{ #category : 'accessing' }
HeraApplicationForTesting >> informedMessages [

	^ informedMessages ifNil: [ informedMessages := OrderedCollection new ]
]
