Feature: Production equipment
  A production manager can reserve company equipment and record external rentals.
  Two productions cannot reserve the same in-house item on overlapping dates.

  Scenario: The manager reserves gear and confirms an external rental instead of double-booking
    Given a production manager with two shows in the same production house
    When the manager adds an operational wireless rack to the inventory
    And reserves the rack for the first show
    Then a reservation for the same rack and date on the second show is rejected
    When the manager records and confirms an external rental for the second show
    Then the show displays a confirmed external rental
