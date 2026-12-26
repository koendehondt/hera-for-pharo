"
I am the editing mode of a text area with a Gherkin script. I plug in a HeraTextStyler to color the script while the user is typing.
"
Class {
	#name : 'HeraEditingMode',
	#superclass : 'RubPlainTextMode',
	#category : 'Hera-UI-Feature Browser',
	#package : 'Hera-UI',
	#tag : 'Feature Browser'
}

{ #category : 'shout' }
HeraEditingMode >> shoutAboutToStyle: aStyler [

	^ true
]

{ #category : 'initialization' }
HeraEditingMode >> updateTextAreaWhenPlugged [

	self textArea withDecoratorNamed: #shoutStyler.
	self textArea shoutStyler styler: HeraTextStyler new.
	super updateTextAreaWhenPlugged
]

{ #category : 'initialization' }
HeraEditingMode >> updateTextAreaWhenUnplugged [

	self textArea withoutShoutStyler.
	super updateTextAreaWhenUnplugged
]
