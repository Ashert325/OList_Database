# Decisions Log

## 2026-11-10: Loading raw data as text

**Context:** when extracting data from a csv file, the columns aren't assigned any data types
**Options considered:** 
A: Let duckdb decide based on the data in the columns
B: I would decide what the data type for each column would be
**Chosen:** B
**Why:** As a personal reason it gives me a better understanding of the data but also from a technical standpoint, the way duckdb reads certain values such as floating point numbers as decimals that go past two decimal places when dealing with data especially cost or price. 
**Tradeoff accepted:** It would take more effort and time, as everytime I would need to clean a layer I would have to cast every column it uses.



## 2026-11-19: Casting delivery date as a date

**Context:** During the staging layer within the orders table there was a choice between casting estimated delivery date as a timestamp or date.
**Options considered:**
A: Set the column as timestamp
B: Set the column as date
**Chosen:** B
**Why:** Because with date, the chances of a delivery on the same day being classed as late would be reduced as with a timestamp if the estimated date is set to 18th Nov 00:00 and the delivery date was 18th Nov 15:00 this would be classed as late since it was past the time even though was on time.
**Tradeoff accepted:** To really check whether a delivery was late or not you would have to convert the remainder of the timestamp columns to a date to make a comparison/check.

## 2026-11-21: Casting order_item_id as an integer

**Context:** order_item_id is the line number within an order (1 to 21). It loads as text.
**Options considered:**
A: keep it as text
B: cast it to integer
**Chosen:** B
**Why:** I imagine from a management point of view using a group or sort by function would be better when the coloumn type is interger rather text as with text there would be cases where "13 could come before 2"
**Tradeoff accepted:** in the worst case, if a non number was picked up in the coloumn this would break the code and we would recieve an error.

## 2026-11-21: Handling not_defined payment types

**Context:** 3 of 103,886 payments have payment_type 'not_defined'. All three are £0.00, a single payment with 1 instalment.
**Options considered:**
A: To keep them as they are
B: Relabel them as 'unknown'
C: Remove these rows
**Chosen:** A
**Why:** This is because, they are not really causing any issues in the data and this is not something that is part of the staging process. Business rules to replace certain wording can be applied at a later stage.
**Tradeoff accepted:** I guess it doesn't make it super clear as to what the not-defined data could suggest.

## 2026-11-24: Casting creation date as a date

**Context:** During the staging layer within the reviews table there was a choice between casting estimated it as a timestamp or date.
**Options considered:**
A: Set the column as timestamp
B: Set the column as date
**Chosen:** B
**Why:** Because with date it just takes away the hassle of that midnight timing issue we also had with delivery date
**Tradeoff accepted:** Again the tradeoff would be we would be losing the time attirbute from timestamp.

## 2026-11-24: Excluding geolocation from staging

**Context:** raw.geolocation maps zip code prefixes to coordinates, but it is not one row per zip. It has 1,000,163 rows for 19,015 prefixes.
**Options considered:**
A: Leave it in raw with no staging model for now
B: Build a one-row-per-zip version (average coordinates, drop bad points)
C: Stage all rows as they are
**Chosen:** A
**Why:** Really it is because it is the simplest options and I am not really losing anything and plus it really isn't necessary in the first version of the model.
**Tradeoff accepted:** If in the case a customer distance/delivery analysis is required, option B can be built in. 

## 2026-12-04: Orders which never arrived

**Context:** In the fact delivery orders table there are just under 3000 orders that have no delivery date due to either being cancelled, unavailable or still in transit.
**Options considered:**
A: Set is_late as 0 for these orders which would count as "on time"
B: Leave is_late as blank
**Chosen:** B
**Why:** Leaving it as blank allows for a more unbiased value in the case analysts require the average of orders that can be judged as either late or not.
**Tradeoff accepted:** It would be simpler and probably easier to set it a 0 and then let the analysts decide on how they would want to handle these entries.

## 2026-12-13: One address per customer in dim_customers

**Context:** dim_customers has one row per person (customer_unique_id). 2,997 people ordered more than once, 252 of them used different addresses on different orders. One row can only hold one address.
**Options considered:**
A: Using the address from their most recent order
B: Used the address from their first order
C: Keep one row per customer_id instead (one per order), so every order keeps its own address
**Chosen:** A
**Why:** To find out where the customer would currently be living, it would be best to look at the most recent order as this would be their current address.
**Tradeoff accepted:** for some people with the older orders, these orders would now show the latest address compared where that order previously went, so some state level delivery figures may be slightly skewed.

## 2026-12-19: Labelling products with no category as 'unknown'

**Context:** 610 of the 32,951 products have no category in the source data.
**Options considered:**
A: Leave the category blank
B: Label them as 'unknown'
**Chosen:** B
**Why:** Blanks are easy to miss in a report, so we use 'unknown' as it shows up as its own group that anyone can see and filter on. I did this in the marts layer because staging is only for cleaning the data, not for business rules like this.
**Tradeoff accepted:** 'unknown' now looks like a real category, so anyone counting categories needs to leave it out.

## 2026-12-19: Using the Portuguese name for untranslated categories

**Context:** 13 products sit in 2 categories that have no English translation.
**Options considered:**
A: Keep the Portuguese category name
B: Write the two translations myself
C: Label them as 'unknown'
**Chosen:** A
**Why:** It happens automatically and keeps the real category name. Labelling them 'unknown' would hide a name we actually know, and writing my own translations means more manual work for me.
**Tradeoff accepted:** The English category column now mixes two languages for these 13 products.