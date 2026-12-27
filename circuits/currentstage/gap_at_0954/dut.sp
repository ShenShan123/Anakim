* Analog Circuits SKY130, analogtobi_0954. See docs/source-audit.md.
.subckt gap_at_0954 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n6 vdd vdd ${pmos} ${mir}
${prefix}2 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}3 n7 vb1 vss vss ${nmos} ${width}
${prefix}4 n8 vb1 vss vss ${nmos} ${width}
${prefix}5 n8 vin2 n7 vss ${nmos} ${width}
${prefix}6 n8 vin1 n7 vss ${nmos} ${width}
${prefix}7 vout1 vin2 n7 vss ${nmos} ${width}
${prefix}8 n6 vin1 n8 vss ${nmos} ${width}
.ends gap_at_0954
