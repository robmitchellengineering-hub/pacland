"""Open the original arithmetic calibration only after reconstructing all 38 symbols."""
from rigidity import replay, rows

vectors, negative = replay()

from export_exchanges import bare, op

assert rows == bare()
data = op.exchange_table().data
assert vectors == data['generators']
assert negative == data['signs']
print("PASS all 38 primitive representatives and 444 signs match the calibrated engine")
