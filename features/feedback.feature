Feature: Peer feedback
  Students share work and receive feedback when their instructor releases it.

  Scenario: A student submits work to an open round
    Given a student belongs to a class with an open round
    When the student signs in and submits their work
    Then the submission is saved
    And unreleased feedback is hidden

  Scenario: An instructor assigns reviewers and releases feedback
    Given a class has an instructor and two submitted works
    When the instructor assigns reviewers
    And an assigned student submits feedback
    And the instructor releases the results
    Then the author can read the feedback

  Scenario: A student cannot enter another class through its URL
    Given a student belongs to a class with an open round
    And there is another private class
    When the student signs in and visits the other class directly
    Then access to the other class is denied
