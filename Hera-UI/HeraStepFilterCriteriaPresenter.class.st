Class {
	#name : 'HeraStepFilterCriteriaPresenter',
	#superclass : 'SpPresenterWithModel',
	#instVars : [
		'includeGivenStepsCheckBox',
		'includeWhenStepsCheckBox',
		'includeThenStepsCheckBox',
		'onlyDeprecatedStepsCheckBox',
		'queryField',
		'onlyEmptyStepsCheckBox',
		'onlyUnusedStepsCheckBox'
	],
	#category : 'Hera-UI-Step Browser',
	#package : 'Hera-UI',
	#tag : 'Step Browser'
}

{ #category : 'initialization' }
HeraStepFilterCriteriaPresenter >> connectPresenters [

	includeGivenStepsCheckBox whenChangedDo: [ :state | self stepFilterCriteria includeGivenSteps: state ].
	includeWhenStepsCheckBox whenChangedDo: [ :state | self stepFilterCriteria includeWhenSteps: state ].
	includeThenStepsCheckBox whenChangedDo: [ :state | self stepFilterCriteria includeThenSteps: state ].
	queryField whenTextChangedDo: [ :text | self stepFilterCriteria query: text ].
	onlyDeprecatedStepsCheckBox whenChangedDo: [ :state | self stepFilterCriteria onlyDeprecatedSteps: state ].
	onlyEmptyStepsCheckBox whenChangedDo: [ :state | self stepFilterCriteria onlyEmptySteps: state ].
	onlyUnusedStepsCheckBox whenChangedDo: [ :state | self stepFilterCriteria onlyUnusedSteps: state ].
]

{ #category : 'layout' }
HeraStepFilterCriteriaPresenter >> defaultLayout [
	"Using exact widths due to https://github.com/pharo-spec/Spec/issues/1845."

	| leftBox middleBox rightBox |
	leftBox := SpBoxLayout newLeftToRight
		hAlignStart;
		vAlignCenter;
		add: includeGivenStepsCheckBox expand: false;
		add: includeWhenStepsCheckBox expand: false;
		add: includeThenStepsCheckBox expand: false;
		yourself.	
	middleBox := SpBoxLayout newLeftToRight
		vAlignCenter;
		add: queryField;
		yourself.	
	rightBox := SpBoxLayout newLeftToRight
		hAlignEnd;
		vAlignCenter;
		add: onlyDeprecatedStepsCheckBox expand: false;
		add: onlyEmptyStepsCheckBox expand: false;
		add: onlyUnusedStepsCheckBox expand: false;
		yourself.	
	^ SpBoxLayout newLeftToRight
		vAlignCenter;
		spacing: 10;
		add: leftBox expand: false;
		add: middleBox expand: true;
		add: rightBox expand: false;
		yourself
]

{ #category : 'initialization' }
HeraStepFilterCriteriaPresenter >> initializePresenters [

	includeGivenStepsCheckBox := self newCheckBox
		addStyle: 'stepTypeCheckBox';
		label: 'Given';
		yourself.
	includeWhenStepsCheckBox := self newCheckBox
		addStyle: 'stepTypeCheckBox';
		label: 'When';
		yourself.
	includeThenStepsCheckBox := self newCheckBox
		addStyle: 'stepTypeCheckBox';
		label: 'Then';
		yourself.
	queryField := self newTextInput.
	onlyDeprecatedStepsCheckBox := self newCheckBox
		addStyle: 'stepFilterCheckBox';
		label: 'Deprecated';
		yourself.
	onlyEmptyStepsCheckBox := self newCheckBox
		addStyle: 'shortStepFilterCheckBox';
		label: 'Empty';
		yourself.
	onlyUnusedStepsCheckBox := self newCheckBox
		addStyle: 'shortStepFilterCheckBox';
		label: 'Unused';
		help: 'Show only the steps that are not used by the features in the scope of this browser';
		yourself
]

{ #category : 'initialization' }
HeraStepFilterCriteriaPresenter >> modelChanged [

	| criteria |
	criteria := self model.
	includeGivenStepsCheckBox state: criteria includeGivenSteps.
	includeWhenStepsCheckBox state: criteria includeWhenSteps.
	includeThenStepsCheckBox state: criteria includeThenSteps.
	queryField text: criteria query.
	onlyDeprecatedStepsCheckBox state: criteria onlyDeprecatedSteps.
	onlyUnusedStepsCheckBox state: criteria onlyUnusedSteps
]

{ #category : 'initialization' }
HeraStepFilterCriteriaPresenter >> setupAfterOpening [

	queryField takeKeyboardFocus
]

{ #category : 'accessing' }
HeraStepFilterCriteriaPresenter >> stepFilterCriteria [

	^ self model
]
