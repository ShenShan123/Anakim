* Analog Circuits SKY130, analogtobi_0434. See docs/source-audit.md.
.subckt port_at_0434 ib1 ib2 vcont1 vcont2 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n11 n11 vss vss ${nmos} ${width}
${prefix}2 n13 n13 vss vss ${nmos} ${width}
${prefix}3 n10 n13 vss vss ${nmos} ${width}
${prefix}4 vout2 vout1 n10 vss ${nmos} ${width}
${prefix}5 vout1 vout2 n10 vss ${nmos} ${width}
${prefix}6 n16 n13 vss vss ${nmos} ${width}
${prefix}7 vout2 n14 n16 vss ${nmos} ${width}
${prefix}8 vout1 n12 n16 vss ${nmos} ${width}
${prefix}9 n15 n11 vss vss ${nmos} ${width}
${prefix}10 vout2 vin1 n15 vss ${nmos} ${width}
${prefix}11 vout1 vin2 n15 vss ${nmos} ${width}
${prefix}12 n14 vin2 ib1 vss ${nmos} ${width}
${prefix}13 n12 vin1 ib1 vss ${nmos} ${width}
R14 vdd vout2 10k
R15 vdd vout1 10k
R16 vdd n14 10k
R17 vdd n12 10k
${prefix}18 n11 vcont1 ib2 vdd ${pmos} ${mir}
${prefix}19 n13 vcont2 ib2 vdd ${pmos} ${mir}
.ends port_at_0434
