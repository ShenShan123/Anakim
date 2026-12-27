* Analog Circuits SKY130, analogtobi_0466. See docs/source-audit.md.
.subckt port_at_0466 ib1 vdd vin1 vout1 vss
R1 n5 vout1 10k
R2 vin1 n6 10k
C3 vss ib1 1p
C4 n6 n5 1p
${prefix}5 vout1 n5 vss vss ${nmos} ${width}
${prefix}6 vout1 n5 ib1 vdd ${pmos} ${mir}
.ends port_at_0466
