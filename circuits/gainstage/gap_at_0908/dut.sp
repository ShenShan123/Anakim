* Analog Circuits SKY130, analogtobi_0908. See docs/source-audit.md.
.subckt gap_at_0908 ib1 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 n8 vin1 ib1 vdd ${pmos} ${mir}
${prefix}2 n10 vin2 ib1 vdd ${pmos} ${mir}
${prefix}3 vout1 n8 vss vss ${nmos} ${width}
${prefix}4 n7 n10 vss vss ${nmos} ${width}
${prefix}5 n9 n10 vss vss ${nmos} ${width}
${prefix}6 n8 vb1 n7 vss ${nmos} ${width}
${prefix}7 n10 vb1 n9 vss ${nmos} ${width}
C8 vout1 n7 1p
R9 vdd vout1 10k
.ends gap_at_0908
