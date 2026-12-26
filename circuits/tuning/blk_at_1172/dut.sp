* Adapted from Analog Circuits SKY130. analogtobi_1172, core. See docs/blocks.md.
.subckt blk_at_1172 vcont1 vcont2 vdd vout1 vout2 vss
${prefix}1 vcont2 n9 vcont2 vdd ${pmos} ${mir}
${prefix}2 vcont2 n6 vcont2 vdd ${pmos} ${mir}
${prefix}3 n8 vcont1 vdd vdd ${pmos} ${mir}
${prefix}4 n7 vcont1 vdd vdd ${pmos} ${mir}
${prefix}5 n9 n6 vss vss ${nmos} ${width}
${prefix}6 n6 n9 vss vss ${nmos} ${width}
${prefix}7 vout2 n9 vss vss ${nmos} ${width}
${prefix}8 vout1 n6 vss vss ${nmos} ${width}
${prefix}9 vdd n8 n9 vss ${nmos} ${width}
${prefix}10 vdd n7 n6 vss ${nmos} ${width}
${prefix}11 n7 n8 n9 vss ${nmos} ${width}
${prefix}12 n8 n7 n6 vss ${nmos} ${width}
.ends blk_at_1172
