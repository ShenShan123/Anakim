* Analog Circuits SKY130, analogtobi_0396. See docs/source-audit.md.
.subckt gap_at_0396 ib1 ib2 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout1 vin1 ib1 vss ${nmos} ${width}
${prefix}2 vout2 vin2 ib2 vss ${nmos} ${mir}
R3 vout2 vdd 10k
R4 vout1 vdd 10k
R5 ib2 ib1 10k
.ends gap_at_0396
