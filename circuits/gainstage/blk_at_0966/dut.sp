* Adapted from Analog Circuits SKY130. analogtobi_0966, core. See docs/blocks.md.
.subckt blk_at_0966 vb1 vb2 vb3 vb4 vdd vin1 vout1 vss
${prefix}1 vout1 vb2 n8 vdd ${pmos} ${mir}
${prefix}2 n8 vb1 vdd vdd ${pmos} ${mir}
${prefix}3 n8 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n8 vin1 vss vss ${nmos} ${width}
${prefix}5 n9 vb4 vss vss ${nmos} ${width}
${prefix}6 vout1 vb3 n9 vss ${nmos} ${width}
.ends blk_at_0966
