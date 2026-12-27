* Analog Circuits SKY130, analogtobi_0920. See docs/source-audit.md.
.subckt gap_at_0920 ib1 ib2 vdd vin1 vin2 vout1 vss
${prefix}1 ib2 ib2 n10 vdd ${pmos} ${mir}
${prefix}2 vss ib2 n9 vdd ${pmos} ${mir}
${prefix}3 vss ib1 n8 vdd ${pmos} ${mir}
${prefix}4 ib1 ib1 n11 vdd ${pmos} ${mir}
${prefix}5 vout1 n7 vdd vdd ${pmos} ${mir}
${prefix}6 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 vin1 n11 vss ${nmos} ${width}
${prefix}8 vout1 vin2 n10 vss ${nmos} ${width}
${prefix}9 n7 vin2 n8 vss ${nmos} ${width}
${prefix}10 n7 vin1 n9 vss ${nmos} ${width}
.ends gap_at_0920
