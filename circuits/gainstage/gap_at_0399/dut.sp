* Analog Circuits SKY130, analogtobi_0399. See docs/source-audit.md.
.subckt gap_at_0399 ib1 ib2 ib3 ib4 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 ib4 vin2 ib2 vss ${nmos} ${width}
${prefix}2 ib3 vin1 ib1 vss ${nmos} ${width}
R3 vout1 vss 10k
R4 vout2 vss 10k
R5 ib1 ib2 10k
${prefix}6 vout1 ib3 vdd vdd ${pmos} ${mir}
${prefix}7 vout2 ib4 vdd vdd ${pmos} ${mir}
${prefix}8 ib2 ib4 vdd vdd ${pmos} ${mir}
${prefix}9 ib1 ib3 vdd vdd ${pmos} ${mir}
.ends gap_at_0399
