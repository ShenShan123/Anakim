* Adapted from Analog Circuits SKY130. analogtobi_1112, core. See docs/blocks.md.
.subckt blk_at_1112 vb1 vb2 vb3 vb4 vcont1 vdd vout1 vout2 vss
${prefix}1 vout1 n10 vdd vdd ${pmos} ${mir}
${prefix}2 vout2 n9 vdd vdd ${pmos} ${mir}
${prefix}3 vout1 vb3 vdd vdd ${pmos} ${mir}
${prefix}4 vout2 vb1 vdd vdd ${pmos} ${mir}
${prefix}5 vout1 vb4 vss vss ${nmos} ${width}
${prefix}6 vout2 vb2 vss vss ${nmos} ${width}
${prefix}7 n10 vcont1 vout2 vss ${nmos} ${width}
${prefix}8 n9 vcont1 vout1 vss ${nmos} ${width}
.ends blk_at_1112
