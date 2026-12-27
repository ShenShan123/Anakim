* Analog Circuits SKY130, analogtobi_0945. See docs/source-audit.md.
.subckt port_at_0945 vdd vin1 vout1 vss
${prefix}1 vout1 n8 vdd vdd ${pmos} ${mir}
${prefix}2 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}3 n5 n8 vdd vdd ${pmos} ${mir}
D4 n7 vss external_d
.model external_d D is=1e-14 n=1 rs=1
R5 n6 vss 10k
${prefix}6 vin1 n5 n7 vss ${nmos} ${width}
${prefix}7 n5 n5 n6 vss ${nmos} ${width}
${prefix}8 n8 vin1 vss vss ${nmos} ${width}
.ends port_at_0945
