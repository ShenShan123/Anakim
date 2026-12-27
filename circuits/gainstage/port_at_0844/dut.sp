* Analog Circuits SKY130, analogtobi_0844. See docs/source-audit.md.
.subckt port_at_0844 ib100 ib101 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout1 ib100 vdd vdd ${pmos} ${mir}
${prefix}2 vout2 ib100 vdd vdd ${pmos} ${mir}
${prefix}3 ib100 ib100 vdd vdd ${pmos} ${mir}
${prefix}4 ib101 ib101 vss vss ${nmos} ${width}
${prefix}5 n8 ib101 vss vss ${nmos} ${width}
${prefix}6 n8 ib101 vss vss ${nmos} ${width}
${prefix}7 vout1 vin2 n8 vss ${nmos} ${width}
${prefix}8 vout2 vin1 n8 vss ${nmos} ${width}
.ends port_at_0844
