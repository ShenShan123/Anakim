* Analog Circuits SKY130, analogtobi_0719. See docs/source-audit.md.
.subckt port_at_0719 ib1 ib2 vb106 vdd vin1 vin2 vout1 vss
C1 n8 n10 1p
C2 n10 ib2 1p
R3 n8 n10 10k
R4 n10 ib2 10k
${prefix}5 vdd vin1 ib2 vss ${nmos} ${width}
${prefix}6 vdd vin2 n8 vss ${nmos} ${width}
${prefix}7 vout1 vout1 vss vss ${nmos} ${width}
${prefix}8 n9 n9 vss vss ${nmos} ${width}
${prefix}9 vout1 vb106 ib1 vdd ${pmos} ${mir}
${prefix}10 n9 n10 ib1 vdd ${pmos} ${mir}
.ends port_at_0719
