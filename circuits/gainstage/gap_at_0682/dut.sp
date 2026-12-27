* Analog Circuits SKY130, analogtobi_0682. See docs/source-audit.md.
.subckt gap_at_0682 ib1 ib2 vdd vin1 vout1 vss
${prefix}1 ib1 ib1 n7 vss ${nmos} ${width}
${prefix}2 n7 n7 vss vss ${nmos} ${width}
${prefix}3 n6 vin1 vss vss ${nmos} ${width}
${prefix}4 vout1 ib1 n6 vss ${nmos} ${width}
${prefix}5 vout1 ib2 vdd vdd ${pmos} ${mir}
${prefix}6 ib2 ib2 vdd vdd ${pmos} ${mir}
.ends gap_at_0682
