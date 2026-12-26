* Complementary CMOS control with two series sampling gates
* Adapted from pinned Git sources. See docs/git-circuits.md.
.subckt git_hd_sampler vin track out vdd vss
${prefix}h0_0 vss track bar vss ${nmos} ${width}
${prefix}h0_1 vdd track bar vdd ${pmos} ${width}
${prefix}h2_0 h2_6 h2_7 vdd vdd ${pmos} ${width}
${prefix}h2_1 vdd h2_8 h2_7 vdd ${pmos} ${width}
${prefix}h2_2 vdd h2_6 en vdd ${pmos} ${width}
${prefix}h2_3 h2_8 track vdd vdd ${pmos} ${width}
${prefix}h2_4 h2_6 h2_7 vss vss ${nmos} ${width}
${prefix}h2_5 vss h2_8 h2_7 vss ${nmos} ${width}
${prefix}h2_6 vss h2_6 en vss ${nmos} ${width}
${prefix}h2_7 h2_8 track vss vss ${nmos} ${width}
${prefix}h10_0 h10_6 h10_7 vdd vdd ${pmos} ${width}
${prefix}h10_1 vdd h10_8 h10_7 vdd ${pmos} ${width}
${prefix}h10_2 vdd h10_6 enb vdd ${pmos} ${width}
${prefix}h10_3 h10_8 bar vdd vdd ${pmos} ${width}
${prefix}h10_4 h10_6 h10_7 vss vss ${nmos} ${width}
${prefix}h10_5 vss h10_8 h10_7 vss ${nmos} ${width}
${prefix}h10_6 vss h10_6 enb vss ${nmos} ${width}
${prefix}h10_7 h10_8 bar vss vss ${nmos} ${width}
Rs vin src 'rsk*1k'
${prefix}sn src en mid vss ${nmos} ${width}
${prefix}sp src enb mid vdd ${pmos} ${width}
${prefix}tn mid en mem vss ${nmos} ${width}
${prefix}tp mid enb mem vdd ${pmos} ${width}
Rbleed mid vss 1g
Chold mem vss 'cpf*1p'
Rleak mem vss 'leakmeg*1meg'
Eread buf vss vol='v(mem,vss)'
Rout buf out 200
.ends git_hd_sampler
