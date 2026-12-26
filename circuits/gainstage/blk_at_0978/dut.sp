* Adapted from Analog Circuits SKY130. analogtobi_0978, core. See docs/blocks.md.
.subckt blk_at_0978 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n7 vdd vdd ${pmos} ${mir}
${prefix}2 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}3 n7 n6 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 vb1 vss vss ${nmos} ${width}
${prefix}5 n8 vb1 vss vss ${nmos} ${width}
${prefix}6 n7 vin2 n8 vss ${nmos} ${width}
${prefix}7 n6 vin1 n8 vss ${nmos} ${width}
.ends blk_at_0978
