* Analog Circuits SKY130, analogtobi_0704. See docs/source-audit.md.
.subckt gap_at_0704 ib1 ib2 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout1 ib2 ib2 vss ${nmos} ${width}
${prefix}2 vout2 ib1 ib2 vss ${nmos} ${mir}
${prefix}3 ib1 vin1 ib1 vss ${nmos} ${mir}
${prefix}4 ib2 vin2 ib1 vss ${nmos} ${mir}
R5 vout1 vin1 10k
R6 vout2 vin2 10k
R7 vdd vout1 10k
R8 vdd vout2 10k
.ends gap_at_0704
