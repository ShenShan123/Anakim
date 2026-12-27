* Analog Circuits SKY130, analogtobi_0397. See docs/source-audit.md.
.subckt gap_at_0397 ib1 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vdd vdd vout2 vdd ${nmos} ${width}
${prefix}2 vdd vdd vout1 vdd ${nmos} ${mir}
${prefix}3 vout1 vin1 ib1 vss ${nmos} ${mir}
${prefix}4 vout2 vin2 ib1 vss ${nmos} ${mir}
.ends gap_at_0397
