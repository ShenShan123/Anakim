* Analog Circuits SKY130, analogtobi_0027. See docs/source-audit.md.
.subckt gap_at_0027 ib1 ib2 vdd vin1 vout1 vss
${prefix}1 vout1 ib1 ib2 vss ${nmos} ${width}
${prefix}2 vdd vin1 ib1 vss ${nmos} ${width}
${prefix}3 vout1 vout1 vdd vdd ${pmos} ${mir}
C4 ib2 vss 1p
.ends gap_at_0027
