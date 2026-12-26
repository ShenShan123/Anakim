* Adapted from Analog Circuits SKY130. analogtobi_1891, core. See docs/blocks.md.
.subckt blk_at_1891 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin1 n9 vss ${nmos} ${width}
${prefix}2 vb1 vin2 n9 vss ${nmos} ${width}
${prefix}3 n9 n7 vss vss ${nmos} ${width}
${prefix}4 vout1 vb1 vdd vdd ${pmos} ${mir}
${prefix}5 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 n7 n7 vss vss ${nmos} ${width}
${prefix}7 n7 n8 vdd vdd ${pmos} ${mir}
${prefix}8 n8 vb2 vss vss ${nmos} ${width}
${prefix}9 vb2 vb2 vss vss ${nmos} ${width}
${prefix}10 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}11 vb2 n8 vdd vdd ${pmos} ${mir}
.ends blk_at_1891
