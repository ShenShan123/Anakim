* Analog Circuits SKY130, analogtobi_0163. See docs/source-audit.md.
.subckt gap_at_0163 ib1 ib2 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout2 vin2 ib1 vss ${nmos} ${width}
${prefix}2 vout1 vin1 ib1 vss ${nmos} ${width}
${prefix}3 vout1 ib2 vdd vdd ${pmos} ${mir}
${prefix}4 vout2 ib2 vdd vdd ${pmos} ${mir}
${prefix}5 ib2 ib2 vdd vdd ${pmos} ${mir}
C6 vout1 vss 1p
C7 vout2 vss 1p
.ends gap_at_0163
