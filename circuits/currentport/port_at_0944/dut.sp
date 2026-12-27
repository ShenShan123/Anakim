* Analog Circuits SKY130, analogtobi_0944. See docs/source-audit.md.
.subckt port_at_0944 vdd vin1 vout1 vss
Q1 vin1 n5 vss external_npn
R2 n5 vss 10k
${prefix}3 n6 vin1 vss vss ${nmos} ${width}
${prefix}4 vout1 n6 vdd vdd ${pmos} ${mir}
${prefix}5 n5 n6 vdd vdd ${pmos} ${mir}
${prefix}6 n6 n6 vdd vdd ${pmos} ${mir}
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends port_at_0944
