extends Resource
## DialogueData - Contains all dialogue data for the game organized by chapter and character.
class_name DialogueData

# Returns dialogue array for a given dialogue ID
static func get_dialogue(dialogue_id: String) -> Array:
	var all_dialogues := _get_all_dialogues()
	return all_dialogues.get(dialogue_id, [])

static func _get_all_dialogues() -> Dictionary:
	return {

  "ch1_deep_receipt": [
    {
      "speaker": "kai",
      "text": "收據底層還留著一段褪色的機器序號。深入讀取會留下不可由休整消除的侵蝕；也可以照原本的方法核對終端。",
      "choices": [
        {
          "text": "深入讀取（侵蝕 +18，休整無法消除）。",
          "next": "read",
          "requires_missing_flags": [
            "deep_receipt_read", "ajie_terminal_verified"
          ],
          "set_flag": "deep_receipt_read",
          "erosion_source": "深入讀取收據重送緩衝",
          "add_erosion": 18
        },
        {
          "text": "不冒險，保留原本查法。",
          "next": "end"
        }
      ],
      "next": "end"
    },
    {
      "speaker": "narrator",
      "text": "緩衝只留下重送序號，沒有客人姓名。帶著序號向阿傑索取當班紙本，才知道機器那晚如何交班。",
      "label": "read",
      "next": "end"
    }
  ],
  "ch2_deep_batch": [
    {
      "speaker": "kai",
      "text": "底座藏著舊維修索引。深入讀取可能補出轉運線索，也會加重記憶缺漏。原本的接收代碼與封條仍可繼續查。",
      "choices": [
        {
          "text": "深入讀取（侵蝕 +18，休整無法消除）。",
          "next": "read",
          "requires_missing_flags": [
            "deep_batch_read"
          ],
          "set_flag": "deep_batch_read",
          "erosion_source": "深入讀取設備維修索引",
          "add_erosion": 18
        },
        {
          "text": "不冒險，保留原本查法。",
          "next": "end"
        }
      ],
      "next": "end"
    },
    {
      "speaker": "narrator",
      "text": "舊索引指向轉運端的同批機台，沒有標示病人身分。到轉運間拿實機底座核對，才能排除只是換殼。",
      "label": "read",
      "next": "end"
    }
  ],
  "ch3_deep_signature": [
    {
      "speaker": "kai",
      "text": "簽章底下還有撤回封包的緩衝序號。深入讀取會加重侵蝕；不讀也能拿市政回執循原路追問。",
      "choices": [
        {
          "text": "深入讀取（侵蝕 +18，休整無法消除）。",
          "next": "read",
          "requires_missing_flags": [
            "deep_signature_read"
          ],
          "set_flag": "deep_signature_read",
          "erosion_source": "深入讀取撤回簽章",
          "add_erosion": 18
        },
        {
          "text": "不冒險，保留原本查法。",
          "next": "end"
        }
      ],
      "next": "end"
    },
    {
      "speaker": "narrator",
      "text": "緩衝保留 R-17 的接收序號。這只證明本地收到資料，還需要市政送出時間與操作簽章一起核對。",
      "label": "read",
      "next": "end"
    }
  ],
  "ch1_receipt_paper": [
    {
      "speaker": "ajie",
      "text": "這個 7 中間多一橫，是我的筆跡。機器一斷線，我就用紙記下重送序號，免得下班還得賠第二筆。紙上可沒客人的名字。",
      "choices": [
        {
          "text": "把序號、紙本與收據放在一起核對。",
          "next": "verified",
          "requires_evidence": "abyss_receipt"
        },
        {
          "text": "先不出示序號。",
          "next": "end"
        }
      ],
      "next": "end"
    },
    {
      "speaker": "narrator",
      "text": "交班紙上那串手寫的序號，和收據上的一樣。斷線後補印，整整晚了七分鐘。",
      "label": "verified",
      "set_flag": "ajie_terminal_verified",
      "set_decision": {
        "ajie_verification_source": "paper"
      }
    },
    {"speaker": "kai", "requires_missing_evidence": "stranger_photo", "text": "（帳對上了。把收據拿給阿傑，問問他還記不記得浩然。）", "next": "end"},
    {"speaker": "kai", "text": "（照片上那張面具，我還得問阿傑。）"}
  ],
  "ch3_batch_check": [
    {
      "speaker": "dr_chen",
      "text": "你帶來的舊索引對上外殼，但先別把它交給病人。底座還有第二組號碼。",
      "choices": [
        {
          "text": "核對底座與維修封條，不接通寫入接口。",
          "next": "checked"
        },
        {
          "text": "先讓機器保持離線，稍後核對。",
          "next": "end"
        }
      ],
      "next": "end"
    },
    {
      "speaker": "narrator",
      "text": "封條確認這台曾經接上覆寫模組。陳醫師把它移出候用區，改由人工交接；你保存設備來源紀錄，沒有把它當成病人的身分證明。",
      "label": "checked",
      "set_flag": "batch_device_quarantined",
      "next": "end"
    }
  ],
  "ch3_erosion_contact": [
    {
      "speaker": "echo_ai",
      "text": "你的義眼緩衝已經分不清哪段聲音來自你。我能接入提示通道，替你排列片段。我的聲音也會搶在你開口前出現。這不是恢復記憶，也不是融合。",
      "choices": [
        {
          "text": "允許接入提示通道，承擔干擾風險。",
          "next": "allow",
          "min_erosion": 85,
          "set_decision": {
            "echo_intrusion": "allowed"
          },
          "set_flag": "erosion_contact_resolved"
        },
        {
          "text": "切斷提示通道，靠紙本與同伴核對。",
          "next": "refuse",
          "set_decision": {
            "echo_intrusion": "refused"
          },
          "set_flag": "erosion_contact_resolved"
        },
        {
          "text": "先離開，不授權接入。",
          "next": "end"
        }
      ],
      "next": "end"
    },
    {
      "speaker": "narrator",
      "text": "你明確打開通道。腦中先響起一句「把我帶出去」，你停住，把它和自己的想法分開寫下。這份授權沒有替你選擇融合，也沒有替你決定案件結局。",
      "label": "allow",
      "next": "end"
    },
    {
      "speaker": "kai",
      "text": "我把接口切回離線。缺的那一段，去問見過的人。",
      "label": "refuse",
      "next": "end"
    }
  ]
,
		"ch2_custody_contact": [
	{
		"speaker": "kid",
		"text": "你拿到原件前，總得知道該找哪一架。我可以拿掉姓名，只比批次和目錄。趙明那邊能查保管簽章，得由你自己交代。",
		"choices": [
			{
				"text": "請趙明查保管簽章；提供設備編號，不附病人資料。",
				"next": "contact_zhao",
				"requires_flag": "trusted_zhao_ming"
			},
			{
				"text": "請小鬼追目錄；只給去識別索引，不傳記憶。",
				"next": "contact_kid"
			},
			{
				"text": "暫不委託，我也能到現場自行核對。",
				"next": "end"
			}
		],
		"next": "end"
	},
	{
		"label": "contact_zhao",
		"speaker": "zhao_ming",
		"text": "編號收到了。我會查誰簽收、封條在哪。回覆只當核對線索；到了總部，你還得看原件上的簽章。這份委託已送出，不能改寫成沒找過我。",
		"set_decision": {
			"custody_contact": "zhao"
		},
		"set_flag": "custody_contact_sent",
		"next": "end"
	},
	{
		"label": "contact_kid",
		"speaker": "kid",
		"text": "我只收目錄索引。舊架號可能還掛著，得追最後一張移交單。別拿我找的位置當鑑定書；到了那裡，你自己驗封條。這份我接了，不轉交別人。",
		"set_decision": {
			"custody_contact": "kid"
		},
		"set_flag": "custody_contact_sent",
		"next": "end"
	}
],
		"ch3_kai_zhao_followup": [
  {
    "speaker": "kai",
    "text": "我記得你把清單翻了面。我在背面寫過一句話。那時候，你知道我也在維護原型嗎？",
    "requires_flags": [
      "kai_memory_2_seen",
      "trusted_zhao_ming"
    ]
  },
  {
    "speaker": "zhao_ming",
    "text": "知道你接過維護。我在調查室看你簽過名。實驗室那頭怎麼用，我不在場。",
    "choices": [
      {
        "text": "核對你親眼見過的簽名。",
        "next": "zhao_signature"
      },
      {
        "text": "先收起清單，之後再談。",
        "next": "end"
      }
    ]
  },
  {
    "label": "zhao_signature",
    "speaker": "narrator",
    "text": "你把清單背面的維護簽名與授權時間並排。簽名能對上；旁邊的手寫異議，沒有撤銷那次權限。"
  },
  {
    "speaker": "zhao_ming",
    "text": "你那天寫完，問我借了打火機。拿到手又還我，說戒了。我以為你會把這件事查到底。"
  },
  {
    "speaker": "kai",
    "text": "我寫了反對的話，卻沒把門關上。這兩件事都留著。",
    "set_flag": "kai_zhao_account_checked",
    "next": "end"
  }
],
		"ch3_kai_xiao_followup": [
  {
    "speaker": "kai",
    "text": "原型的回寫權限是我開的。我說過先求穩定，再補同意。你當時拿這句話做了什麼？",
    "requires_flags": [
      "kai_memory_2_seen",
      "xiao_confronted"
    ]
  },
  {
    "speaker": "dr_xiao",
    "text": "你把它當成待辦，我把它當成能繼續跑的許可。每次測試都有人催下一次。",
    "choices": [
      {
        "text": "拿授權時間核對那次維護。",
        "next": "kai_scope"
      },
      {
        "text": "先停止追問，回查紀錄。",
        "next": "end"
      }
    ]
  },
  {
    "label": "kai_scope",
    "speaker": "narrator",
    "text": "授權時間與你記得的維護批次一致。它能核對你的參與；蕭博士當時怎麼想，仍是他的說法。"
  },
  {
    "speaker": "kai",
    "text": "我讓權限留下來，是我的事。後來有人喊停，你繼續寫入，是另一件。"
  },
  {
    "speaker": "dr_xiao",
    "text": "是。你沒替我簽那次覆核。你也別指望那份覆核能把你的簽名遮住。"
  },
  {
    "speaker": "kai",
    "text": "不遮。把兩份分開存。",
    "set_flag": "kai_xiao_account_checked",
    "next": "end"
  }
],
		"ch3_kai_account_response": [
  {
    "speaker": "narrator",
    "text": "清單、授權時間與兩人的回答放在一起。你可以確認自己參與過維護，不能靠一段回憶補出全部經過。",
    "choices": [
      {
        "text": "留下具名維護說明，連同來源保存。",
        "next": "kai_account_signed"
      },
      {
        "text": "保留未確定的部分，列出待查問題。",
        "next": "kai_account_pending"
      },
      {
        "text": "暫時收起，稍後再決定。",
        "next": "end"
      }
    ]
  },
  {
    "label": "kai_account_signed",
    "speaker": "kai",
    "text": "我簽自己的部分。清單上的名字、權限和時間，不會因為我失憶就換一個人。",
    "set_decision": {
      "kai_account_response": "signed"
    },
    "set_flag": "kai_account_response_recorded",
    "next": "end"
  },
  {
    "label": "kai_account_pending",
    "speaker": "kai",
    "text": "先列出我能確認的事。誰催下一次、我收到過哪些回覆，還要查。簽名原件照樣保存。",
    "set_decision": {
      "kai_account_response": "pending"
    },
    "set_flag": "kai_account_response_recorded",
    "next": "end"
  }
],
		"ch3_lab_arrival": [
			{"speaker": "narrator", "text": "實驗室的隔板後傳來維持器的聲音。蕭博士站在遠端工作桌旁；設備側面的離線終端仍然亮著。"},
			{"speaker": "kai", "text": "我可以先找浩然，核對設備報告與出口，也可以先拿紀錄問蕭博士。進了這扇門，不表示得照他的順序談。", "next": "end"}
		],
		"ch3_device_report": [
			{"speaker": "narrator", "text": "維持椅側面刻著 M-3，控制器運行第六版。終端有第四版展示稿，以及第六版簽署報告。第六版才列出這台設備的隔離程序。", "choices": [
				{"text": "核對 M-3、第六版及本地簽章。", "next": "device_sequence"},
				{"text": "第四版有治療成功率，直接照做。", "next": "device_wrong"},
				{"text": "先離開，也可以改問蕭博士。", "next": "end"}
			], "next": "end"},
			{"label": "device_wrong", "speaker": "kai", "text": "成功率不能告訴我怎麼斷線。版本與設備也對不上。維持器仍穩定運作，先保留現況，再查一次。", "next": "end"},
			{"label": "device_sequence", "speaker": "narrator", "text": "簽章、設備序號與運行版本一致。程序要求：先停止遠端寫入，確認離線維持穩定，才解除接口與固定帶。", "choices": [
				{"text": "保留維持功能，先隔離寫入。", "next": "device_verified"},
				{"text": "先拔掉所有電源，再檢查。", "next": "device_unsafe"},
				{"text": "暫停核對。", "next": "end"}
			], "next": "end"},
			{"label": "device_unsafe", "speaker": "kai", "text": "那會連維持功能一起切掉。我還沒動手，先重新核對順序。", "next": "end"},
			{"label": "device_verified", "speaker": "kai", "text": "我保存報告、設備序號及簽章來源。找到浩然、準備好離線出口，就能按程序救人。至於誰下令繼續覆寫，仍要另外追問。", "evidence_source": "設備報告與機台簽章", "give_evidence": "overwrite_report", "set_flag": "hq_device_report_checked", "next": "end"}
		],
		"ch3_ghost_support": [
			{"speaker": "ghost", "requires_decisions": {"ghost_followup_choice": "repaired"}, "text": "先說好，只接這一次。新地址不給你，證詞也不給。接應器留在舊頻道，你別追過來。"},
			{"speaker": "ghost", "mood": "cautious", "text": "我能替你守一次窗口：撤離門，或原件傳輸。選定後我就得守在那一頭，不能來回換。另一件事要你自己核對，仍然做得到。", "choices": [
				{"text": "把協助留給浩然撤離。", "next": "support_rescue_confirm", "requires_missing_flags": ["hao_ran_rescued"]},
				{"text": "協助核對原件的傳輸與保管。", "next": "support_evidence_confirm", "requires_missing_flags": ["core_evidence_secured"]},
				{"text": "先不分派，我自己查。", "next": "end"}
			], "next": "end"},
			{"label": "support_rescue_confirm", "speaker": "ghost", "text": "確認後，我守撤離門。伺服器的來源與保管鏈要你自己查；設備隔離也不能由我代做。", "choices": [
				{"text": "確認，請守撤離門。", "next": "support_rescue", "requires_decisions": {"hq_ghost_support": "none"}, "requires_missing_flags": ["hao_ran_rescued"]},
				{"text": "還沒決定。", "next": "end"}
			], "next": "end"},
			{"label": "support_rescue", "speaker": "ghost", "text": "接應器切到門控頻道。你到實驗室準備出口時，我會回送離線門的狀態。", "set_decision": {"hq_ghost_support": "rescue"}, "next": "end"},
			{"label": "support_evidence_confirm", "speaker": "ghost", "text": "確認後，我留在原件傳輸端。你得自己比對維修表，確認浩然的離線出口。", "choices": [
				{"text": "確認，請守原件傳輸端。", "next": "support_evidence", "requires_decisions": {"hq_ghost_support": "none"}, "requires_missing_flags": ["core_evidence_secured"]},
				{"text": "還沒決定。", "next": "end"}
			], "next": "end"},
			{"label": "support_evidence", "speaker": "ghost", "text": "接應器切到只讀傳輸頻道。我替你核對接收端，文件本身的簽章仍要你確認。", "set_decision": {"hq_ghost_support": "evidence"}, "next": "end"}
		],
		"ch3_core_custody": [
			{"speaker": "kai", "text": "趙明簽過的停用單只管測試帳號。我把運費另列，順著原來的專案碼找保管簿。", "requires_flag": "stop_notice_done"},
			{"speaker": "kai", "text": "授權令有專案碼，伺服器也有展示摘要。我得找到簽署原件的保管紀錄，再封存。選哪一種查法？", "choices": [
				{"text": "使用幽靈保留的原件傳輸窗口。", "next": "core_ghost", "requires_decisions": {"hq_entry_route": "ghost", "hq_ghost_support": "evidence"}},
				{"text": "以企業資格具名調閱，保留本次紀錄。", "next": "core_corporate", "requires_decisions": {"hq_entry_route": "corporate"}, "requires_missing_flags": ["hq_corporate_access_disabled"]},
				{"text": "自行比對紙本交接簿與機架封條。", "next": "core_offline"},
				{"text": "依趙明回覆核對保管簽章。", "next": "core_zhao", "requires_decisions": {"custody_contact": "zhao"}, "requires_flags": ["custody_contact_sent", "trusted_zhao_ming"]},
				{"text": "沿小鬼找到的索引追查移交單。", "next": "core_kid", "requires_decisions": {"custody_contact": "kid"}, "requires_flag": "custody_contact_sent"},
				{"text": "停用企業資格，改用紙本核對。", "next": "core_offline", "requires_decisions": {"hq_entry_route": "corporate"}, "requires_missing_flags": ["hq_corporate_access_disabled"], "set_flag": "hq_corporate_access_disabled"},
				{"text": "先不調閱，稍後再選。", "next": "end"}
			], "next": "end"},
			{"label": "core_ghost", "speaker": "ghost", "text": "接收端和機架封條的編號一致。這是只讀傳輸，沒有帶走機架內的檔案。你核對授權令與原件簽章，我只替你守住傳輸端。", "choices": [
				{"text": "比對授權令、原件簽章與接收編號。", "next": "core_ghost_verified"},
				{"text": "先離開；協助仍留在傳輸端。", "next": "end"}
			], "next": "end"},
			{"label": "core_ghost_verified", "speaker": "kai", "text": "三處編號與簽章相符。保管鏈已核對，可以封存資金流向。幽靈留在傳輸端，撤離門要我自己確認。", "set_flag": "hq_core_verified", "set_decision": {"hq_core_method": "ghost"}, "next": "end"},
			{"label": "core_corporate", "speaker": "narrator", "text": "具名調閱已登記。螢幕先顯示對外摘要；旁邊的稽核欄列出簽署原件與保管編號。這次調閱會留在行動紀錄。", "set_flag": "hq_named_lookup_used", "choices": [
				{"text": "核對稽核欄的原件簽章與授權令。", "next": "core_corporate_verified"},
				{"text": "摘要蓋了公司章，直接當原件。", "next": "core_summary_wrong"},
				{"text": "退出調閱；保留已發生的紀錄。", "next": "end"}
			], "next": "end"},
			{"label": "core_summary_wrong", "speaker": "kai", "text": "公司章只能指出誰做了摘要，不能代替原件。我還沒封存；可以重查稽核欄，或改走紙本保管鏈。", "next": "end"},
			{"label": "core_corporate_verified", "speaker": "kai", "text": "原件簽章、保管編號與授權令對上了。我連同具名調閱回執一起保存，不能日後只留下對我有利的部分。", "set_flag": "hq_core_verified", "set_decision": {"hq_core_method": "corporate"}, "next": "end"},
			{"label": "core_offline", "speaker": "narrator", "text": "紙本簿記著：K-6 的付款原件放在 C 架，封條 031。A 架只有展示摘要。C 架封條和接收簿都有同一位保管者的簽章。", "choices": [
				{"text": "用 K-6、C 架、031 逐項比對授權令。", "next": "core_offline_verified"},
				{"text": "A 架離門最近，先認定它是原件。", "next": "core_offline_wrong"},
				{"text": "保留現況，稍後重查。", "next": "end"}
			], "next": "end"},
			{"label": "core_offline_wrong", "speaker": "kai", "text": "位置方便不代表來源正確。A 架只放摘要，保管編號也不同。我沒有取走任何東西，可以重新比對。", "next": "end"},
			{"label": "core_offline_verified", "speaker": "kai", "text": "授權令、紙本接收簿和 C 架原件的簽章相符。我記下核對方式與原件位置，接下來可以封存。", "set_flag": "hq_core_verified", "set_decision": {"hq_core_method": "offline"}, "next": "end"},
			{"label": "core_zhao", "speaker": "zhao_ming", "text": "回覆上有接收簿的簽章編號：K-6、C 架、031。旁邊那張蓋章摘要是後來做的，別混在一起。", "choices": [{"text": "對照授權令、接收簿與現場封條三者。", "next": "core_zhao_verified"}, {"text": "有趙明署名，直接當作原件。", "next": "core_contact_wrong"}, {"text": "先收回覆，稍後自己核對。", "next": "end"}], "next": "end"},
			{"label": "core_zhao_verified", "speaker": "kai", "text": "回覆給了我簽章編號，原件上也找到了同一組。三處逐項對上，我把趙明回覆和現場核對分開記。", "set_flag": "hq_core_verified", "set_decision": {"hq_core_method": "zhao"}, "next": "end"},
			{"label": "core_kid", "speaker": "kid", "text": "舊目錄還指向 B 架，最新移交單寫著轉到 C 架，封條 031。我能追到這一步，裡面的付款紀錄得你核對。", "choices": [{"text": "沿最新移交單到 C 架，再比對 K-6 與 031。", "next": "core_kid_verified"}, {"text": "舊目錄也有 K-6，直接封存 B 架。", "next": "core_contact_wrong"}, {"text": "先保存索引，稍後重查。", "next": "end"}], "next": "end"},
			{"label": "core_contact_wrong", "speaker": "kai", "text": "回覆和目錄只能帶路，不能代替現場原件。我還沒封存，可以重查，也能改走紙本交接簿。", "next": "end"},
			{"label": "core_kid_verified", "speaker": "kai", "text": "最新移交單把 B 架的舊位置接到 C 架。原件的 K-6、031 和授權令對上了；我保留舊目錄，免得後來的人又走回去。", "set_flag": "hq_core_verified", "set_decision": {"hq_core_method": "kid"}, "next": "end"}
		],
		"ch3_prepare_exit": [
			{"speaker": "kai", "text": "進來時畫的彎道正好可以反著走。三號門後的第一個轉角，我先替浩然留下標記。", "requires_flag": "hq_marks_used"},
			{"speaker": "kai", "text": "下水道那次，燈比人快了三拍。我把手從確認鍵上移開，等通道另一頭傳回第二聲。", "requires_flag": "channel_delay_done"},
			{"speaker": "kai", "text": "先確認一條通往屋頂避難間的離線出口。準備出口不會移動浩然；找到他、核對隔離報告後，才能真正救援。", "choices": [
				{"text": "請幽靈回報保留的撤離門。", "next": "exit_ghost", "requires_decisions": {"hq_entry_route": "ghost", "hq_ghost_support": "rescue"}},
				{"text": "使用企業資格開門，留下具名紀錄。", "next": "exit_corporate", "requires_decisions": {"hq_entry_route": "corporate"}, "requires_missing_flags": ["hq_corporate_access_disabled"]},
				{"text": "自行核對維修表與離線門。", "next": "exit_offline"},
				{"text": "停用企業資格，自己核對出口。", "next": "exit_offline", "requires_decisions": {"hq_entry_route": "corporate"}, "requires_missing_flags": ["hq_corporate_access_disabled"], "set_flag": "hq_corporate_access_disabled"},
				{"text": "先不準備。", "next": "end"}
			], "next": "end"},
			{"label": "exit_ghost", "speaker": "ghost", "text": "三號門回送離線狀態，門後的避難間沒有連接寫入設備。我會守住這頭；你仍要自己按隔離程序帶他過來。", "set_flag": "hq_exit_ready", "set_decision": {"hq_exit_method": "ghost"}, "next": "end"},
			{"label": "exit_corporate", "speaker": "narrator", "text": "企業門控記下身份與開門用途。你先確認門後通往離線避難間，再保存回執；浩然仍在設備旁，這只是出口準備。", "set_flags": ["hq_exit_ready", "hq_named_lookup_used"], "set_decision": {"hq_exit_method": "corporate"}, "next": "end"},
			{"label": "exit_offline", "speaker": "narrator", "text": "維修表寫著：排水停機時，三號門可手動開啟，通往離線避難間。貨梯則連著遠端門控。你比對門牌、隔離燈和實際通道。", "choices": [
				{"text": "確認三號門、停機燈與離線通道一致。", "next": "exit_offline_ready"},
				{"text": "貨梯會動，直接把它當撤離路線。", "next": "exit_wrong"},
				{"text": "暫停，回頭重新確認。", "next": "end"}
			], "next": "end"},
			{"label": "exit_wrong", "speaker": "kai", "text": "貨梯仍受遠端門控，不能把會動當作安全。我還沒移動浩然，先核對離線通道。", "next": "end"},
			{"label": "exit_offline_ready", "speaker": "kai", "text": "門牌、隔離燈和避難間對上了。我記下手動開門位置，試過回程再關好門；不用任何人的身份，也有人能在裡面鎖門。", "set_flag": "hq_exit_ready", "set_decision": {"hq_exit_method": "offline"}, "next": "end"}
		],
		"ch3_disable_corporate": [
			{"speaker": "kai", "text": "停用後，企業具名調閱和開門都不能再用，仍可自行查紙本與離線出口。已取得的材料保留，使用過的身份與調閱紀錄也不會消失。", "choices": [
				{"text": "確認停用，後續自行核對。", "next": "corporate_disabled"},
				{"text": "暫時保留資格。", "next": "end"}
			], "next": "end"},
			{"label": "corporate_disabled", "speaker": "narrator", "text": "你拔下資格憑證，保存停用回執。企業入口的使用歷史仍在，紙本保管簿與離線門仍可調查。", "set_flag": "hq_corporate_access_disabled", "next": "end"}
		],
"ch2_branch_direction": [
			{
				"speaker": "kid", "text": "換方向我來接線，之前的紀錄都留著。今晚一邊交接，另一邊就停止收件。紙本也算，讀過的地方回去看不扣次數。", "next": "end",
				"choices": [
					{"text": "改查交割後室：只辦限用引介，不交家庭備份。", "next": "switch_market", "requires_chapter_route": "clinic"},
					{"text": "改查轉介站，停用後室引介。", "next": "switch_clinic", "requires_chapter_route": "black_market"},
					{"text": "維持現在的方向。", "next": "end"}
				]
			},
			{
				"speaker": "snake", "text": "這張引介只讓你站進交割後室，不是正和的員工證。你要看完整交割表，使用紀錄會留下你的名字。現在仍可以不辦。", "label": "switch_market", "next": "end",
				"choices": [
					{"text": "確認改查市場。", "next": "switched_market", "set_decision": {"chapter_2_route": "black_market"}},
					{"text": "先不換。", "next": "end"}
				]
			},
			{"speaker": "kid", "text": "好了，走下水道就能到交割後室。前台才查身份晶片，從底下進去只看引介。", "label": "switched_market", "next": "end"},
			{"speaker": "mei_ling", "text": "你給過誰的副本，就把名字寫給我。不要用現在願意幫忙，當作前面的事沒發生。我會聽陳醫師說接收站怎麼查。", "label": "switch_clinic", "requires_decisions": {"accepted_snake_deal": true}},
			{
				"speaker": "kid", "text": "停用引介，改聯絡接收站？之前留下的具名紀錄和交易都不會因為換路消失。", "next": "end",
				"choices": [
					{"text": "確認停用引介，改查轉介站。", "next": "switched_clinic", "set_decision": {"chapter_2_route": "clinic"}, "set_flag": "auction_invitation_revoked"},
					{"text": "保留原方向。", "next": "end"}
				]
			},
			{"speaker": "dr_chen", "text": "到網咖旁那個離線等候站。我在電話這頭，先看接收簿，不要把每張退件都算成一個人。", "label": "switched_clinic", "next": "end"}
		],
  "ch2_referral_enter": [
    {
      "speaker": "narrator",
      "text": "叫號機亮著，空椅上卻只有一件摺好的雨衣。玻璃後的接收簿攤在同一頁，紙角被風吹得一下一下響。"
    },
    {
      "speaker": "dr_chen",
      "text": "我不能離開診所，但電話會留著。左邊叫號紙寫「轉介」，右邊簽收欄卻是空白。先比對案件代碼。"
    },
    {
      "speaker": "kai",
      "text": "有人的一整晚，被夾在這兩個欄位中間。",
      "next": "end"
    }
  ],
  "ch2_referral_number": [
    {
      "speaker": "kai",
      "text": "透過壓痕，R-17 的退件日期露出來了：同一份申請重印兩次。旁邊 R-71 的接收簽名屬於另一個案件。",
      "show_item": "referral_routing_stub"
    },
    {
      "speaker": "dr_chen",
      "text": "你要把哪兩段放在一起？",
      "choices": [
        {
          "text": "同一個 R-17 的轉介與空白簽收。",
          "next": "referral_correct",
          "set_flag": "referral_number_checked"
        },
        {
          "text": "把 R-71 的簽名當成 R-17 已接收。",
          "next": "referral_wrong"
        },
        {
          "text": "先保存，稍後判讀。",
          "next": "end"
        }
      ],
      "next": "end"
    },
    {
      "speaker": "dr_chen",
      "text": "那是另一個人的回條。字只差一個位置，也不能把他的床位借來填這個空白。",
      "label": "referral_wrong",
      "next": "end"
    },
    {
      "speaker": "kai",
      "text": "我留下同一案件的兩個時間。簽收空白，還不能說是沒人來；接收方可能被換過。市政檔案室能查原本的轉介。",
      "label": "referral_correct",
      "next": "end"
    }
  ],
  "ch2_manual_referral": [
			{"speaker": "kai", "text": "我已經核過改派回條。現在收筆，今晚就沒有機會替浩然等回電，也沒法把整批回條送進去。", "requires_flag": "referral_reroute_checked"},
			{
				"speaker": "dr_chen", "text": "原件你帶著。我只抄日記頁碼和清單編號，浩然的接收人先空著。這一聯送出去，今晚就不能追加，交割後室也會停止收件。", "next": "end", "show_handoff_cost": "clinic",
				"choices": [
					{"text": "只留頁碼和編號，結束兩邊交接。", "next": "file_copy", "set_flags": ["ch2_branch_complete", "medical_paper_filed"]},
					{"text": "先不交，回頭繼續查。", "next": "end"}
				]
			},
			{"label": "file_copy", "speaker": "kai", "text": "我把日記夾回外套。值班員在「有人來問」那欄蓋了章。再往右一格，連個墨點都沒有。", "next": "end"}
		],
  "ch2_manual_market": [
			{"speaker": "kai", "text": "我已經查過交割表了。還能改選保帳或追設備。現在只交存根，查過的痕跡照樣會留下。", "requires_flag": "auction_access_resolved"},
			{
				"speaker": "mask_merchant", "text": "這張存根只記貨單號碼，不留姓名。你一交，我就把帳頁和派送單收走，今晚轉介站也會停止收件。還沒想好，就先拿著。", "next": "end", "show_handoff_cost": "black_market",
				"choices": [
					{"text": "只登記存根號碼，結束兩邊交接。", "next": "file_copy", "set_flags": ["ch2_branch_complete", "market_paper_filed"]},
					{"text": "先不交，回頭繼續查。", "next": "end"}
				]
			},
			{"label": "file_copy", "speaker": "kai", "text": "我收起日記和名單。存根上有一排號碼，貨物是誰、要去哪裡，兩欄都空著。", "next": "end"}
		],
  "ch2_referral_reassigned": [
    {
      "speaker": "kid",
      "text": "R-17 回執原本指向獨立接收站，這張附頁卻改成正和的治療佇列。撤回被當成新的轉介，沒有等到當事人再回答。",
      "show_item": "referral_routing_stub"
    },
    {
      "speaker": "kai",
      "text": "能從這裡確認什麼？",
      "choices": [
        {
          "text": "同一案件改派接收方，還要核對實驗室有沒有收到。",
          "next": "referral_reroute_correct",
          "set_flag": "referral_reroute_checked"
        },
        {
          "text": "R-17 就是浩然，直接把名字補上。",
          "next": "referral_reroute_wrong"
        },
        {
          "text": "保留觀察，晚點再核對。",
          "next": "end"
        }
      ],
      "next": "end"
    },
    {
      "speaker": "kid",
      "text": "欄位空著，就讓它空著。要找浩然，先從倉庫的轉運清單查他的接收碼。",
      "label": "referral_reroute_wrong",
      "next": "end"
    },
    {
      "speaker": "dr_chen",
      "text": "我把改派回條留一份。找到浩然的接收代碼後，回等候站打電話；我要有人親口說會接他，不只讓一台機器蓋章。",
      "label": "referral_reroute_correct",
      "next": "end"
    }
  ],
  "ch2_referral_priority": [
			{"speaker": "kai", "text": "浩然日記的維修委託，對上倉庫清單裡另一個接收代碼。不是 R-17。現在可以替他查接收，也能先把整批改派資料交出去。"},
			{
				"speaker": "dr_chen", "text": "這支電話今晚只能排一件。你選浩然，我就等接收人回電。選整批，先封存改派回條。電話一掛，交割後室也會停止收件。", "next": "end",
				"choices": [
					{"text": "先替浩然確認接收，整批紀錄離線保留。", "next": "medical_patient", "set_flag": "ch2_branch_complete", "set_decision": {"ch2_medical_priority": "patient"}},
					{"text": "先封存整批改派紀錄，浩然先由離線照護承接。", "next": "medical_batch", "set_flag": "ch2_branch_complete", "set_decision": {"ch2_medical_priority": "batch"}},
					{"text": "先不交接，回去整理。", "next": "end"}
				]
			},
			{"speaker": "dr_chen", "text": "這次有名字、有回電時間了。我記下接收人，但床位不等於人已經救出。你去找浩然，我守著這通電話。", "label": "medical_patient", "next": "end"},
			{"speaker": "dr_chen", "text": "整批回條進離線保管。浩然先用原本的照護安排，接收窗口我會繼續問。這不是誰比較值得救，是今晚誰先得到回覆。", "label": "medical_batch", "next": "end"}
		],
  "ch2_auction_enter": [
    {
      "speaker": "narrator",
      "text": "前台的音樂隔著厚門，只剩低低的震動。交割櫃上沒有人的名字，只有批號和磨過又貼新的封條。"
    },
    {
      "speaker": "mask_merchant",
      "text": "看封條可以，別打開匣子。你要的是來路，還是裡面的生活？兩種價格不一樣。"
    },
    {
      "speaker": "kai",
      "text": "我先看誰把價格貼上去。",
      "next": "end"
    }
  ],
  "ch2_auction_batch": [
    {
      "speaker": "kai",
      "text": "新標籤寫著新貨，銅扣下面卻留下同一批舊維修壓痕。交割時刻晚於重貼封條，沒有一處寫著誰的名字。",
      "show_item": "auction_dispatch_seal"
    },
    {
      "speaker": "kai",
      "text": "哪一個說法有足夠依據？",
      "choices": [
        {
          "text": "同批設備重貼標籤；人的身份還要另查。",
          "next": "auction_batch_correct",
          "set_flag": "auction_batch_checked"
        },
        {
          "text": "標成新貨，所以來源一定不同。",
          "next": "auction_batch_wrong"
        },
        {
          "text": "先保存封條掃描。",
          "next": "end"
        }
      ],
      "next": "end"
    },
    {
      "speaker": "mask_merchant",
      "text": "標籤能換，銅扣沒換。你要相信廣告，也得先學會看價格。",
      "label": "auction_batch_wrong",
      "next": "end"
    },
    {
      "speaker": "kai",
      "text": "我把新舊批號並排記下，不打開任何人的記憶。倉庫底座能核對維修批次。",
      "label": "auction_batch_correct",
      "next": "end"
    }
  ],
  "ch2_auction_access": [
			{"speaker": "snake", "text": "引介能調出簽收欄。用一次，名字就印在回條上，換路也抹不掉。以後你想公開查案經過，這張也得一起交。"},
			{
				"speaker": "kai", "text": "留在外面也能看封條和交接時間。看不到簽名，照樣能選擇保帳頁或查設備。", "next": "end",
				"choices": [
					{"text": "具名查簽收，公開時附上調閱紀錄。", "next": "auction_named", "set_flag": "auction_access_resolved", "set_decision": {"ch2_market_access": "named"}},
					{"text": "只查公開欄位，簽收人留白。", "next": "auction_public", "set_flag": "auction_access_resolved", "set_decision": {"ch2_market_access": "public"}},
					{"text": "先不選。", "next": "end"}
				]
			},
			{"speaker": "narrator", "text": "你的名字印在調閱回條上。交割表多出簽收欄，這張引介沒有變成正和通行證。", "label": "auction_named", "set_flag": "auction_invitation_used", "next": "end"},
			{"speaker": "kai", "text": "我把公開批號和交接時刻抄在紙上。玻璃後面還有一欄，只看得見一支筆擱在上頭。", "label": "auction_public", "next": "end"}
		],
  "ch2_auction_priority": [
			{"speaker": "narrator", "text": "下一批機箱開始封櫃。倉庫日記、受害者清單與這裡的批號對上了，面具商人把即將收回的帳頁壓在手下。", "show_item": "auction_dispatch_seal"},
			{
				"speaker": "mask_merchant", "text": "帳頁要回櫃，貨要離門。你先保哪一邊？手一鬆，另一邊就只剩幾欄。你點頭，今晚轉介站也會停止收件。", "next": "end",
				"choices": [
					{"text": "先保住可查的帳頁，放棄跟車。", "next": "market_ledger", "set_flag": "ch2_branch_complete", "set_decision": {"ch2_market_priority": "ledger"}},
					{"text": "先核對當晚設備去向，保留局部帳目。", "next": "market_dispatch", "set_flag": "ch2_branch_complete", "set_decision": {"ch2_market_priority": "dispatch"}},
					{"text": "暫停交接，先想清楚。", "next": "end"}
				]
			},
			{"speaker": "kai", "text": "調閱回條和簽收欄一起進了封袋。車已經走了，只來得及抄下第一站。", "label": "market_ledger", "next": "end", "requires_decisions": {"ch2_market_access": "named"}},
			{"speaker": "kai", "text": "我只封了玻璃外能抄到的帳頁，簽收欄還是空的。抬頭一看，月台上的車燈已經滅了。", "next": "end"},
			{"speaker": "kai", "text": "我趕在關門前抄下車次和設備接收站。等我回來，帳頁已經收走了，紙上只留下前幾行。", "label": "market_dispatch", "next": "end"}
		],
		"ch3_recovery_quiet": [
			{"speaker": "narrator", "text": "你把調查紀錄反扣在桌上。隔壁的浩然看著紙杯，指尖停在杯緣旁，像在等某個熟悉的動作回來。"},
			{"speaker": "hao_ran", "text": "他們一直問我想起多少。你能不能先問……我現在想做什麼？", "choices": [{"text": "我可以坐一會兒，不問案子的事。", "next": "quiet_stay", "set_flag": "recovery_quiet_resolved", "set_decision": {"recovery_company": "stay"}}, {"text": "你想自己試試，我就在門外。", "next": "quiet_space", "set_flag": "recovery_quiet_resolved", "set_decision": {"recovery_company": "space"}}, {"text": "先讓醫師完成檢查，晚點再來。", "next": "end"}], "next": "end"},
			{"label": "quiet_stay", "speaker": "hao_ran", "text": "那你坐吧。我不想講話，但現在也不想一個人聽那盞燈。"},
			{"speaker": "narrator", "text": "你陪他等杯壁上的水珠滑到底。沒有得到新證詞；幾分鐘之後，他自己把杯子拿了起來。", "next": "end"},
			{"label": "quiet_space", "speaker": "hao_ran", "text": "好。門別全關，我看得見你就行。這次我想自己拿水。"},
			{"speaker": "narrator", "text": "你退到門邊，讓醫師留在能看見他的地方。紙杯在桌上輕輕移動了一下，你沒有搶先伸手。", "next": "end"},
		],
		"ch2_archive_returned_index": [
			{"speaker": "narrator", "text": "退件推車外貼著不含姓名的公開索引。三張紙寫著同一個代碼 R-17，退回理由卻依次是「資料不齊」「轉介中」「請重新申請」。"},
			{"speaker": "kid", "text": "老頭，你打算怎麼記這三張？", "choices": [{"text": "同一案件的三次退回，分開記日期。", "next": "index_checked", "set_flag": "archive_index_checked"}, {"text": "先記成三名失蹤者，再累加總數。", "next": "index_wrong"}, {"text": "先不下結論。", "next": "end"}], "next": "end"},
			{"label": "index_wrong", "speaker": "kid", "text": "等等，代碼一樣。你把窗口踢回來的次數算成人數了。這能證明人被流程困住，不能憑空多出兩個受害者。再看一次也來得及。", "next": "end"},
			{"label": "index_checked", "speaker": "kai", "text": "同一個人，被要求從頭開始三次。我留下三個日期，沒有把他算成三個人。公開時，這條退件經過也得有人回答。", "next": "end"},
		],
		"ch1_scan_grid": [
			{"speaker": "kai", "grid_comparison": true, "text": "箱蓋內側有兩組紀錄。我把市電和備援監控的刻度對齊。"},
			{"speaker": "kai", "grid_comparison": true, "requires_flag": "card_read_street_camera_gap", "text": "鏡頭收過遠端遮蔽指令。至於原檔有沒有被刪，光看這兩排時間還看不出來。"},
			{"speaker": "kai", "grid_comparison": true, "text": "路燈恢復後，監控還黑著。剩下這段，該怎麼記？", "choices": [{"text": "分開記錄停電與監控缺口。", "next": "grid_infrastructure", "set_flag": "grid_review_resolved", "set_decision": {"grid_interpretation": "infrastructure"}}, {"text": "先把剩下的缺口列為人為嫌疑。", "next": "grid_sabotage", "set_flag": "grid_review_resolved", "set_decision": {"grid_interpretation": "sabotage"}}, {"text": "保存掃描，稍後判讀。", "next": "end"}], "next": "end"},
			{"label": "grid_infrastructure", "speaker": "kai", "text": "我在時間線上畫了兩條線。網咖附近的市政離線檔案室，還留著不依賴監控系統的紙本回執；下一段調查去那裡核對。", "next": "end"},
			{"label": "grid_sabotage", "speaker": "kai", "text": "我先寫上「疑似人為」，沒填名字。得帶著這兩排時間去市政檔案室對回執。", "next": "end"}
		],
		"ch2_scan_warehouse_batch": [
			{"speaker": "narrator", "text": "鷹眼掃過設備底座，磨損下露出相同的維修批號。浩然的那張椅子不是孤例。抽屜裡還有兩份資料：病床接收代碼與設備運送封條。"},
			{"speaker": "kai", "text": "帶走哪份資料先核對？都不含私人記憶，但能幫上的事情不同。", "choices": [{"text": "先整理接收代碼，替其他人找照護去處。", "next": "batch_patients", "set_flag": "warehouse_batch_resolved", "set_decision": {"warehouse_priority": "patients"}}, {"text": "先核對運送封條，保住設備的追查線。", "next": "batch_provenance", "set_flag": "warehouse_batch_resolved", "set_decision": {"warehouse_priority": "provenance"}}, {"text": "先保存底座掃描。", "next": "end"}], "next": "end"},
			{"label": "batch_patients", "speaker": "kai", "text": "我把接收代碼交給陳醫師核查空床，不交出受害者姓名。救出浩然後，復健轉運間能收到分開的接收回覆。", "next": "end"},
			{"label": "batch_provenance", "speaker": "kai", "text": "我封存運送批號與拍攝位置。照護仍按正常程序申請；轉運間那台設備可以幫我確認同一批機器是否仍被當成普通復健器材搬走。", "next": "end"}
		],
		"ch2_civic_archive_enter": [
			{"speaker": "narrator", "text": "雨水在檔案室窗外流成細線。報案窗口搬走了，沒人搬走這些紙：受理、轉介、撤回，每一次按鍵都印過一張。"},
			{"speaker": "kid", "text": "老頭，這回不用撬鎖。我從網咖連上公共閱覽機，只有時間、案件代碼與接收單位。姓名還在封櫃裡，別亂開。"},
			{"speaker": "kai", "text": "這裡的時鐘也延遲過。配電箱那段監控缺口，不能只靠差幾分鐘就指認有人刪片。", "requires_decisions": {"grid_interpretation": "sabotage"}, "set_flag": "grid_hypothesis_corrected"},
			{"speaker": "kai", "text": "路燈時間與錄影時間分開記，現在才看得出紙本回執是第三個來源。", "requires_decisions": {"grid_interpretation": "infrastructure"}},
			{"speaker": "narrator", "text": "閱覽機吐出半截紙。用鷹眼中央的小圈掃過紙邊，找到壓痕後，調查清單也會記下它的位置。", "next": "end"}
		],
		"ch2_scan_withdrawal_queue": [
			{"speaker": "kai", "text": "壓印層不是被塗掉的人名，而是另一個時間：代碼 R-17 的撤回申請在晚間九點十四分受理，系統卻在九點二十一分把它重新送到正和的治療佇列。"},
			{"speaker": "kid", "text": "受理不代表實驗室看過。要追責，還缺對方終端的接收與覆核紀錄。這張回執先證明「請求沒有停在窗口」。"},
			{"speaker": "kid", "text": "檔案室允許暫停這條轉介規則，或用不對應任何病人的測試代碼觀察下一站。你要哪一種？", "choices": [{"text": "申請暫停錯誤轉介，先擋住下一張。", "next": "archive_frozen", "set_flag": "archive_route_resolved", "set_decision": {"archive_route": "frozen"}}, {"text": "先用空白測試代碼追蹤接收站。", "next": "archive_observed", "set_flag": "archive_route_resolved", "set_decision": {"archive_route": "observed"}}, {"text": "保存回執，暫不改動轉介。", "next": "end"}], "next": "end"},
			{"label": "archive_frozen", "speaker": "kid", "text": "轉介窗口已回覆暫停，後續申請改成人工受理。這只處理市政端，不會遠端停掉病人的維持設備。實驗室是否無視撤回，仍要找本地紀錄。", "next": "end"},
			{"label": "archive_observed", "speaker": "kid", "text": "測試碼抵達實驗室覆核站；沒有放進真人姓名或病歷。窗口收到異常回報後也改成人工受理。你多拿到一個接收站編號，可用來追問蕭博士。", "next": "end"}
		],
		"ch2_scan_dispatch_clock": [
			{"speaker": "narrator", "text": "後門刷卡機保留著清潔班次與設備出貨的列印計數。鷹眼對齊機械滾輪的壓痕：備忘錄標示的停用日後，仍有同批設備離開大樓。"},
			{"speaker": "kai", "text": "「停用」與「停止出貨」是兩回事。這份紀錄能追問企業後續，不能單獨證明某人囚禁浩然。", "choices": [{"text": "封存完整機台序號，交給獨立核驗。", "next": "dispatch_sealed", "set_flag": "dispatch_record_resolved", "set_decision": {"dispatch_record": "sealed"}}, {"text": "先提供去識別時間摘要，提醒接收單位。", "next": "dispatch_redacted", "set_flag": "dispatch_record_resolved", "set_decision": {"dispatch_record": "redacted"}}, {"text": "保存滾輪掃描，稍後決定。", "next": "end"}], "next": "end"},
			{"label": "dispatch_sealed", "speaker": "kai", "text": "原件封存，對外只說有待核對的設備批次。趙明之後能以完整序號查出簽收者，公開前還得保護無關員工。", "next": "end"},
			{"label": "dispatch_redacted", "speaker": "kai", "text": "摘要提醒接收單位暫停使用疑似批次，不含員工姓名。完整序號仍封在我的底檔，沒有把去識別摘要冒充足以定罪的原件。", "next": "end"}
		],
		"ch3_scan_override_console": [
			{"speaker": "kai", "text": "外面寫著等待通知，裡面卻簽了繼續。R-17 的撤回，比這個簽章還早。"},
			{"speaker": "dr_xiao", "text": "撤回送去覆核了。你只盯著時間，當時病人是什麼情況，你問過嗎？維持程序不能說切就切。"},
			{"speaker": "kai", "text": "這欄是寫入排程。維持器有自己的控制。你動的是哪一邊？"},
			{"speaker": "narrator", "text": "蕭博士把視線移回螢幕，沒有回答。你保存接收時間與本地簽章；要追問撤回的來處，還能拿市政回執比對。", "next": "end"}
		],
		"ch3_xiao_record_challenge": [
			{"speaker": "dr_xiao", "text": "資料都拿來了？放這裡。你想問哪一筆？", "choices": [{"text": "資金來自正和，所以是你按下繼續。", "next": "challenge_funding", "requires_evidence": "zhengtek_funding"}, {"text": "出示緩衝序號，只追問本地是否收到資料。", "next": "challenge_buffer", "requires_flag": "deep_signature_read"}, {"text": "回執、接收碼、本地簽章一致；為何繼續寫入？", "next": "challenge_admitted", "requires_flag": "eye_withdrawal_scanned"}, {"text": "目前只能確認本地簽章，保留未核對的部分。", "next": "challenge_disputed", "set_flag": "xiao_record_challenge_resolved", "set_decision": {"xiao_accountability": "disputed"}}, {"text": "先回去比對資料。", "next": "end"}], "next": "end"},
			{"label": "challenge_funding", "speaker": "dr_xiao", "text": "正和付的錢，我沒否認。可你拿著付款單，就知道那天誰坐在終端前？撤回是哪一張，什麼時候送到的？", "next": "end"},
			{"label": "challenge_admitted", "speaker": "dr_xiao", "mood": "calm", "text": "R-17。我記得，送去覆核了。那個時候停下來，病人後面的反應誰負責？"},
			{"speaker": "kai", "text": "回執在這裡。你收到以後，寫入還在繼續。", "choices": [
				{"text": "維持器能單獨運行。為什麼連寫入也留下？", "next": "challenge_controls"},
				{"text": "你簽了「待覆核」。簽之前，看過撤回嗎？", "next": "challenge_receipt"},
				{"text": "先停在這裡，回去核對（尚未取得供述）。", "next": "end"}
			], "next": "end"},
			{"label": "challenge_controls", "speaker": "dr_xiao", "mood": "conflicted", "text": "能單獨運行。那套控制是我簽的，我當然知道。", "next": "challenge_admission"},
			{"label": "challenge_receipt", "speaker": "dr_xiao", "mood": "conflicted", "text": "看過。「待覆核」也是我填的。我想再留一點時間。", "next": "challenge_admission"},
			{"label": "challenge_admission", "speaker": "narrator", "text": "蕭博士的手停在桌沿。他張了張口，沒有立刻出聲。"},
			{"speaker": "dr_xiao", "mood": "cracking", "text": "一停，正和就會把病例和設備帶走。我怕他們把整個原型收回去。撤回我看過了，寫入……是我讓它繼續的。", "set_flag": "xiao_record_challenge_resolved", "set_decision": {"xiao_accountability": "admitted"}},
			{"speaker": "kai", "text": "這段我會留著，連同你的簽章。正和要拿走什麼，我也會查。", "requires_decisions": {"xiao_accountability": "admitted"}},
			{"speaker": "kai", "text": "市政那邊已經暫停轉介。後面的人先擋下來了，前面這些，還得一筆一筆查。", "requires_decisions": {"xiao_accountability": "admitted", "archive_route": "frozen"}},
			{"speaker": "kai", "text": "我們送的測試碼也到了同一站。回執、接收碼，還有你剛才這段話，我一起留下。", "requires_decisions": {"xiao_accountability": "admitted", "archive_route": "observed"}, "next": "end"},
			{"speaker": "narrator", "text": "供述是補充資料；正式公開仍要核驗三份核心原件。", "requires_decisions": {"xiao_accountability": "admitted"}, "next": "end"},
			{"label": "challenge_buffer", "speaker": "dr_xiao", "text": "這個序號是我們的接收緩衝，我認得。你能證明它進來了；送出時是不是已經撤回、我何時看過，還得拿其他紀錄對。", "set_decision": {"xiao_accountability": "local_only"}, "next": "end"},
{"label": "challenge_disputed", "speaker": "kai", "text": "本地簽章我留著。送達那一段還沒對完，就先留空，這次問話記為有爭議。", "next": "end"}
		],
		"ch3_recovery_annex_enter": [
{"speaker": "dr_chen", "text": "等候站那通電話有回覆，浩然的接收人願意留下姓名。整批改派的核對還在等下一個窗口。", "requires_decisions": {"ch2_medical_priority": "patient"}},{"speaker": "dr_chen", "text": "整批改派回條有人接下了。浩然仍由原本的離線照護先承接，個別窗口我會繼續問。", "requires_decisions": {"ch2_medical_priority": "batch"}},
			{"speaker": "narrator", "text": "轉運間的門比實驗室薄，裡面沒有寫入椅的嗡鳴。浩然已在隔壁接受觀察；這間空房暫時用來準備他的下一段路。"},
			{"speaker": "dr_chen", "text": "倉庫那份接收代碼有回覆了。另兩名受害者的床位已開始個別確認，還不能說他們都獲救。浩然的轉運照常優先處理。", "requires_decisions": {"warehouse_priority": "patients"}},
			{"speaker": "kai", "text": "轉運機的底座與倉庫同一批。運送封條已補拍封存；先把設備交給獨立人員檢查，不把外觀像病床當成安全證明。", "requires_decisions": {"warehouse_priority": "provenance"}},
			{"speaker": "narrator", "text": "牆上的終端雖然拔了線，仍亮著待送燈。鷹眼能看清資料會送到誰手上。", "next": "end"}
		],
		"ch3_scan_recovery_route": [
			{"speaker": "kai", "text": "終端待送的是回診時間、接收醫師與病人代碼，沒有私人記憶；預設收件者卻包含企業的設備承包商。"},
			{"speaker": "hao_ran", "text": "今天不要再替我一次勾完。陳醫師可以知道怎麼接手，承包商不需要知道我在哪裡。"},
			{"speaker": "dr_chen", "text": "可以改成紙本雙人交接。慢一些，但全程離線。也可以刪掉承包商地址，只傳給指定醫師。送出前，再讓浩然確認。", "choices": [{"text": "紙本雙人交接；接受多等一班轉運。", "next": "recovery_paper", "set_flag": "recovery_route_resolved", "set_decision": {"recovery_channel": "paper"}}, {"text": "只送指定醫師，由浩然逐項確認。", "next": "recovery_direct", "set_flag": "recovery_route_resolved", "set_decision": {"recovery_channel": "direct"}}, {"text": "先保留離線狀態，稍後決定。", "next": "end"}], "next": "end"},
			{"label": "recovery_paper", "speaker": "hao_ran", "text": "那就等下一班。交接表由兩個人簽，我也留一張。這裡有人照看我，你可以繼續查案；別為了趕時間再替我接回去。", "next": "end"},
			{"label": "recovery_direct", "speaker": "hao_ran", "text": "我看過接收醫師與三個欄位，同意只送這一份。傳送完成就移除這次聯絡路由。下一次回診，再問一次。", "next": "end"}
		],
		"ch3_scan_memory_anchor": [
			{"speaker": "kai", "text": "我記得自己替測試椅做過維護。可是片段上的日期，比我手邊的工單早了一天。"},
			{"speaker": "echo_ai", "text": "那是匯入時間，不是事情發生的時間。鷹眼能對齊標記，不能替你決定哪一段感受是真的。"},
			{"speaker": "kai", "text": "能確認的先寫在紙上，不能確認的留空。恢復之後，我可能不記得為什麼接下這件案子。"},
			{"speaker": "echo_ai", "text": "你可以留一份由他人核對的生活紀錄，也可以只給醒來的自己留封信。這些是外部路標，都不保證保住今天的你。", "choices": [{"text": "找美玲核對近期事件，寫成可更正的紀錄。", "next": "anchor_shared", "set_flag": "memory_anchor_resolved", "set_decision": {"continuity_record": "shared"}}, {"text": "只留密封私信，由醒來的自己決定要不要看。", "next": "anchor_private", "set_flag": "memory_anchor_resolved", "set_decision": {"continuity_record": "private"}}, {"text": "先保存時間標記，暫時不寫。", "next": "end"}], "next": "end"},
			{"label": "anchor_shared", "speaker": "narrator", "text": "你從記憶片段退開，接通避難間的有線通訊。美玲開始說她親自經歷的事。"},
			{"speaker": "mei_ling", "text": "我只能核對我們一起經歷的事：你何時接下委託、何時回撥、浩然何時離開實驗室。你以前是誰，我不替你補。"},
			{"label": "anchor_shared_end", "speaker": "kai", "text": "紀錄分成可確認與待核對兩欄。姓名和接收時間另封，不送進迴響。若我醒來不相信它，也能從每一項的來源重新問起。", "next": "end"},
			{"label": "anchor_private", "speaker": "kai", "text": "信封寫著今天的日期。我只寫自己現在知道的事，沒有替醒來的人下命令。罪證另行封存；這封信不是案件原件的唯一副本。", "next": "end"}
		],
		"ch1_badge_use": [
			{"speaker": "narrator", "text": "你把委託信壓在考勤機旁，照著工作證輸入工號。失聯那天以後，紙帶竟然又走了一格。"},
			{"speaker": "kai", "text": "隔天早上六點十分。浩然回來打過卡？"},
			{"speaker": "narrator", "text": "你把紙帶拉直。出勤那欄沒動，往右兩格才印著小字。「工號代理，補登一次」。"},
			{"speaker": "kai", "text": "差點就打給她了。先查是誰替這個工號補的。", "set_flag": "badge_use_done"}
		],

		"ch1_batch_log": [
			{"speaker": "narrator", "text": "你把晶片翻過來。裂口切掉了批號前半截，剩下的六碼，設備日誌裡只有一筆對得上。"},
			{"speaker": "kai", "text": "一整夜都在提取，怎麼只開了一張工單？"},
			{"speaker": "narrator", "text": "你把那行拉到最右。工作室承接的這一批，工單寫的是「代辦」。交貨憑條還得拿編號去查。"},
			{"speaker": "kai", "text": "（先抄下批號。這枚晶片的插腳都裂了，我可沒有第二次機會。）", "set_flag": "batch_log_done"}
		],

		"ch1_return_call": [
			{"speaker": "kai", "text": "妳去報案，等叫號的時候，有人找過妳嗎？"},
			{"speaker": "mei_ling", "text": "有。另一通，打到我手機上。有人問「林小姐，妳還在等嗎？」我一聽是個男的，就喊了浩然的名字。"},
			{"speaker": "mei_ling", "text": "他停了一下，說他坐一號窗口。問我願不願意先回家等。我說不願意。"},
			{"speaker": "narrator", "text": "美玲伸手把手機翻過來，螢幕朝下。"},
			{"speaker": "mei_ling", "text": "那晚家裡那一聲，我沒接到。到了警署，電話一響，我就接了。哪裡還敢等第二聲。", "set_flag": "return_call_done"}
		],

		"ch1_custody": [
			{"speaker": "narrator", "text": "你把退案單遞進窗口，請對方替你留住街口失訊前後的影像。他把紙從玻璃底下推了回來。"},
			{"speaker": "kai", "text": "七分鐘的空白，前後各留一分鐘也行。"},
			{"speaker": "narrator", "text": "窗口裡伸出一支筆，在紙角畫了兩個框。「影像去市政保管科。這裡只留受理簿，退回的也留。」"},
			{"speaker": "kai", "text": "兩本簿子，得分開調。先找美玲的那一頁。", "set_flag": "custody_done"}
		],

		"ch1_ticket_stub": [
			{"speaker": "narrator", "text": "你把濕掉的號碼單放到玻璃上。末兩碼相同的退件有六筆。你把紙翻面，讓窗口看那行工作室地址。"},
			{"speaker": "narrator", "text": "對方遞出一張複寫存根。連「層」字最後那一捺，都歪到同一個地方。窗口欄刮掉了一小塊。"},
			{"speaker": "kai", "text": "只剩個「一」。把存根號帶去市政檔案室，應該找得到第一聯。", "set_flag": "ticket_stub_done"}
		],

		"ch1_player_note": [
			{"speaker": "kai", "text": "別重啟，別連網。這兩個鍵你都貼住了，怎麼剩一個？"},
			{"speaker": "narrator", "text": "你拿起便條，紙角有一圈淺淺的凹痕。摺回原來的樣子，剛好套在機身側邊一顆凸起的方鍵上。"},
			{"speaker": "mei_ling", "text": "他用砂紙磨了很久。說人暈起來，手摸過去也得知道怎麼停。"},
			{"speaker": "kai", "text": "我摸到那個缺口了。電源先拔著，等我問過醫師。", "set_flag": "player_note_done"}
		],

		"ch1_stop_test": [
			{"speaker": "kai", "text": "這幾份病歷都提到握手錯誤。回放到一半，人說不出話，怎麼讓機器停？"},
			{"speaker": "dr_chen", "text": "有個病人，醒來第一件事是把床邊的鈴扯下來。他說按了半天，我都沒理他。"},
			{"speaker": "dr_chen", "text": "我去翻機器的紀錄。按下去了，螢幕也停了。聲音還在他耳朵裡走。"},
			{"speaker": "kai", "text": "下次先拿一段沒人說話的聲音試。給他一個自己能停的東西。", "set_flag": "stop_test_done"}
		],

		"ch1_empty_chair": [
			{"speaker": "kai", "text": "收據是二號包廂的。照片裡，浩然旁邊還空著一張椅子。有人出去過？"},
			{"speaker": "ajie", "text": "那把椅子有一條腿短。你看底下，墊了半張酒單。我塞的。"},
			{"speaker": "ajie", "text": "客人要我加一張，問他要幾個杯子，他說兩個。後來我只洗了兩個。"},
			{"speaker": "kai", "text": "椅子算一張。多來一個人，先別算。", "set_flag": "empty_chair_done"}
		],

		"ch1_booth_table": [
			{"speaker": "narrator", "text": "你把照片放大。面具糊成一團，桌牌背面反倒照得很清楚。二號，右下角缺了一塊。"},
			{"speaker": "kai", "text": "二號桌的帳對上了。飲料兩份，座位三份。"},
			{"speaker": "narrator", "text": "多出的一席底下有枚小小的鐘。鐘旁邊沒有客人的名字，只有起算時間。", "set_flag": "booth_table_done"}
		],

		"ch1_clearance_fee": [
			{"speaker": "narrator", "text": "你把三支鏡頭的延遲起點疊在付款單上。就在那一刻，包廂帳上開始算一筆留位費。"},
			{"speaker": "kai", "text": "三分鐘整，到鏡頭恢復就停。清場這一欄，收了零元。"},
			{"speaker": "narrator", "text": "你抄下費目編號。這筆錢跟著包廂結了，誰下令讓鏡頭慢三分鐘，單子上沒寫。", "set_flag": "clearance_fee_done"}
		],

		"ch2_counter_receipt": [
			{"speaker": "narrator", "text": "檔案員把一號窗口的存根放在燈箱上。你對過美玲的字，又把取號機的三次轉窗紀錄攤開。"},
			{"speaker": "kai", "text": "四小時，沒有人工簽收。那通勸她回家的電話呢？"},
			{"speaker": "narrator", "text": "你打給美玲，念出簿底那一格「當事人自行離場」。墨水印得很淺，勾選時間比最後一次轉窗還早。來電的人沒署名。"},
			{"speaker": "mei_ling", "text": "我在。我連洗手間都沒敢去。凱，那張紙……你能不能留給我？我要自己跟他們說。", "set_flag": "counter_receipt_done"}
		],

		"ch2_proxy_order": [
			{"speaker": "narrator", "text": "你把晶片批號和 J-06 填進代辦查詢。服務台送回一張票根，票根背面印著浩然的工號。你按票根上的分機撥到櫃檯，蛇女接了起來。"},
			{"speaker": "kai", "text": "六點十分，跟補登一樣。這行「代理」後面怎麼又是他的名字？"},
			{"speaker": "snake", "text": "市場的代辦欄會沿用上一手的工號。收貨的人不填，紙上就印兩遍。你想拿這個找人，可要白跑了。"},
			{"speaker": "kai", "text": "說話的人還找不到。倒是這一格，哪天有人拿來替浩然簽字，連筆都不用借。", "set_flag": "proxy_order_done"}
		],

		"ch2_offline_test": [
			{"speaker": "narrator", "text": "倉庫的工具箱裡有一只帶缺口的方鍵。你照著便條上的壓痕比了比，撥通診所，把耳機靠近話筒。"},
			{"speaker": "dr_chen", "text": "外接線拔了嗎？好。用測試音，別接到人身上。聽得到嗎？"},
			{"speaker": "narrator", "text": "第一聲響過，你按住方鍵。耳機裡剩下陳醫師的呼吸。你鬆開手，等了十秒，聲音也沒自己接著走。"},
			{"speaker": "dr_chen", "text": "找個乾淨袋子裝好。下次要用，先讓聽的人自己試一遍。", "set_flag": "offline_test_done"}
		],

		"ch2_empty_seat": [
			{"speaker": "narrator", "text": "你用訂位碼調出舊價目表。二號包廂第三個座位，三分鐘。你撥了吧台的公用電話，請當班的阿傑幫忙查一個費目。"},
			{"speaker": "kai", "text": "「器材留位，按分鐘計費。」難怪只有兩個杯子。"},
			{"speaker": "ajie", "text": "原來箱子也算一位。我那天把酒單撕了一半，還替它墊了椅子。"},
			{"speaker": "kai", "text": "（阿傑猜是箱子。我只敢在照片背面寫「器材費」。這筆帳還看不出誰付的錢。）", "set_flag": "empty_seat_done"}
		],

		"ch3_counter_receipt": [
			{"speaker": "mei_ling", "text": "我只肯交自己那張存根。別把浩然的事印到報紙上。你公開案子那天，陪我再去排一次隊，好不好？", "choices": [{"text": "答應陪美玲遞補件，保留家屬隱私。", "next": "counter_receipt_accept"}, {"text": "先等一下，定案前再談。", "next": "end"}], "next": "end"},
			{"label": "counter_receipt_accept", "speaker": "mei_ling", "text": "這次我帶兩瓶水。叫到我的號碼，我自己站起來。", "set_flag": "counter_receipt_ready"}
		],

		"ch3_proxy_order": [
			{"speaker": "hao_ran", "text": "我剛看過你的票根了。他們連我的名字都能自己印。你要是跟他們談條件，能不能多寫一行？", "choices": [{"text": "列明工號不得代簽，要求本人確認。", "next": "proxy_order_accept"}, {"text": "先等一下，定案前再談。", "next": "end"}], "next": "end"},
			{"label": "proxy_order_accept", "speaker": "hao_ran", "text": "字寫得慢也等我。筆先放在這兒，別替我拿。", "set_flag": "proxy_order_ready"}
		],

		"ch3_offline_test": [
			{"speaker": "hao_ran", "text": "這個缺口我摸得出來。要是待會兒醒來的人換成你，你想先聽什麼？", "choices": [{"text": "讓浩然試停鍵，約好播放前先問。", "next": "offline_test_accept"}, {"text": "先等一下，定案前再談。", "next": "end"}], "next": "end"},
			{"label": "offline_test_accept", "speaker": "narrator", "text": "浩然親手按停測試音，又把方鍵轉了半圈，讓缺口朝著你的拇指。你在紙袋上寫下六個字，交給他保管。", "set_flag": "offline_test_ready"}
		],

		"ch1_case_materials_review": [
			{"speaker": "narrator", "requires_evidences": ["commission_letter", "work_id", "abyss_receipt"], "requires_flag": "knows_workshop_location", "text": "信、工作證、深淵酒吧的收據。你把工作證翻過來，背面是美玲的字。東區第七街，地下層。", "next": "end"},
			{"speaker": "narrator", "text": "你倒出委託袋裡的東西。美玲把失聯日期寫在信上，工作室地址則抄在工作證背面：東區第七街，地下層。", "evidence_source": "美玲留下的委託袋", "give_evidence": "commission_letter"},
			{"speaker": "kai", "text": "永恆記憶。地址倒是不難找。", "evidence_source": "美玲留下的委託袋", "give_evidence": "work_id", "set_flag": "knows_workshop_location"},
			{"speaker": "narrator", "text": "袋底還夾著一張深淵酒吧的收據。你展平折角，把它和工作證一起收好。", "evidence_source": "美玲留下的委託袋", "give_evidence": "abyss_receipt", "next": "end"}
		],
		"ch1_compare_seven": [
			{"speaker": "kai", "text": "街口少了七分鐘。你這張收據，晚了七分鐘。"},
			{"speaker": "ajie", "text": "巧吧？盯著這個交易編號看。它重送幾次，跟街口的鏡頭黑多久，有什麼關係？"},
			{"speaker": "kai", "requires_evidence": "abyss_surveillance_delay_log", "text": "還有後室那三支鏡頭，延遲三分鐘。這筆我也分開記。"},
			{"speaker": "narrator", "text": "你把兩個七分鐘分開抄在筆記上。街口的錄影和收銀機的紙帶，還缺一樣能把它們連起來的東西。", "set_flag": "two_sevens_compared"}
		],

		"ch1_bar_booking": [
			{"speaker": "kai", "text": "收據底下這半串預約碼，誰訂的位？"},
			{"speaker": "ajie", "text": "那一欄是訂位的。付錢的在另一欄。你在我這裡請人喝過酒就知道，兩個人都能留空。"},
			{"speaker": "kai", "requires_evidence": "masked_client_receipt", "text": "（後室那張單子倒是留了付款代碼。不能把兩欄當成同一個人。）"},
			{"speaker": "narrator", "text": "你在收據背面分開寫下「訂位」和「付款」。兩邊都沒填人名。", "set_flag": "bar_booking_done"}
		],

		"ch1_bar_access": [
			{"speaker": "kai", "text": "清場那三分鐘，用的是你的權限碼。誰還能用？"},
			{"speaker": "ajie", "mood": "suspicious", "text": "交班時，後面那台機器要等下一個人接手才登出。收錢的事我認。你要我從一個代碼認出坐在那裡的人，我辦不到。"},
			{"speaker": "kai", "requires_decisions": {"ajie_verification_source": "paper"}, "text": "那張交班紙能核對收銀機補印，沒記誰坐在監控前。"},
			{"speaker": "narrator", "text": "阿傑在櫃檯下數小費。旁邊擱著兩個薪資袋，寫著「代班」的那只還是空的。"},
			{"speaker": "ajie", "mood": "angry", "requires_decisions": {"ajie_statement": "coerced"}, "requires_missing_flags": ["ajie_statement_retracted"], "text": "你塞給我一個名字還不夠？這個人連話都沒跟你說過。"},
			{"speaker": "ajie", "requires_flag": "ajie_statement_retracted", "text": "那個指認，你肯撤。這孩子的名字上了扣薪單，找誰撤？"},
			{"speaker": "ajie", "mood": "cooperative", "requires_decisions": {"ajie_statement": "voluntary"}, "text": "剛才你肯坐下來跟我對那七分鐘。能不能再看一眼，這小子的班是幾點開始的？"},
			{"speaker": "ajie", "requires_decisions": {"ajie_statement": "withheld"}, "text": "你答應過不把我列成證人。這孩子也別寫進去。"},
			{"speaker": "ajie", "text": "店裡說交班沒交乾淨，扣了他一晚的錢。我收的那筆還在抽屜裡。拿出來補給他，他問我哪來的。"},
			{"speaker": "kai", "text": "你怎麼說？"},
			{"speaker": "ajie", "mood": "nervous", "text": "……我把抽屜關了。"},
			{"speaker": "narrator", "text": "你留著兩個代碼，把操作人那格空下來。", "set_flag": "bar_access_done"}
		],

		"ch1_ajie_followup": [
			{"speaker": "kai", "text": "視野邊緣還留著一道亮痕。我把收據移到沒有反光的地方，等字重新清楚。", "min_erosion": 3, "max_erosion": 17, "kai_observation": "ajie_glare"},
			{"speaker": "ajie", "text": "紙別對著燈。字在紙上，不會跑。", "min_erosion": 3, "max_erosion": 17},
			{"speaker": "kai", "text": "亮痕壓住了收據上的數字。我停下來，把紙放平。", "min_erosion": 18, "kai_observation": "ajie_glare", "choices": [
				{"text": "先看紙本，確認自己要問的那一行。", "next": "ajie_status_paper"},
				{"text": "把問題拆開，請阿傑一次只回答一件。", "next": "ajie_status_repeat"}
			]},
			{"label": "ajie_status_resume", "speaker": "kai", "text": "我把要核對的地方指出來。先從你能確認的說。", "min_erosion": 18},
			{"speaker": "ajie", "mood": "suspicious", "requires_flag": "ajie_statement_retracted", "text": "更正我看到了。帳本給你。要我再簽一次，免談。"},
			{"speaker": "ajie", "mood": "suspicious", "requires_decisions": {"ajie_statement": "coerced"}, "requires_missing_flags": ["ajie_statement_retracted"], "text": "上回那個名字是你逼我說的，別又拿來問我認不認得。"},
			{"speaker": "ajie", "mood": "cooperative", "requires_decisions": {"ajie_statement": "voluntary"}, "text": "帳要再對一遍也行。面具擋成這樣，你別問我那張臉。"},
			{"speaker": "ajie", "requires_decisions": {"ajie_statement": "withheld"}, "text": "上回講好了，查帳可以，別把我列成證人。"},
			{"speaker": "ajie", "requires_decisions": {"ajie_statement": "none"}, "requires_evidence": "stranger_photo", "text": "傳給你的就是原圖。放再大，也看不穿那張面具。"},
			{"speaker": "narrator", "requires_evidence": "stranger_photo", "text": "阿傑朝後室偏了偏頭，繼續擦他的杯子。", "next": "end"},
			{"speaker": "ajie", "text": "是我們的收據。浩然那晚進了二號包廂，裡頭那位戴著全息面具。喏，照片在這。"},
			{"speaker": "narrator", "text": "照片傳到你的終端上。放大後，面具底下仍看不見五官。阿傑朝後室偏了偏頭。", "evidence_source": "阿傑提供的包廂照片", "give_evidence": "stranger_photo", "set_flag": "ajie_told_about_meeting", "next": "end"},
			{"label": "ajie_status_paper", "speaker": "narrator", "text": "你用指尖沿著紙上的一行往下讀，將想問的事寫在旁邊。", "next": "ajie_status_resume"},
			{"label": "ajie_status_repeat", "speaker": "ajie", "text": "可以。一件一件問，別替我把沒說的接上去。", "next": "ajie_status_resume"}
		],
		"ch1_eye_ajie_statement": [
			{"speaker": "narrator", "text": "收據下緣磨得發白。你把它壓在吧台上，手指停在最後一行。", "set_flag": "eye_ajie_receipt_scanned"},
			{"speaker": "kai", "text": "（七分鐘。卡在機器上，還是另有別的事？）", "choices": [
				{"text": "先查七分鐘是否來自終端延遲。", "next": "hypothesis_terminal", "set_decision": {"ajie_hypothesis": "terminal", "ajie_hypothesis_status": "pending"}},
				{"text": "阿傑會不會把補印的時間當成了結帳時間？", "next": "hypothesis_witness", "requires_evidence": "stranger_photo", "set_decision": {"ajie_hypothesis": "witness", "ajie_hypothesis_status": "pending"}},
				{"text": "查查這七分鐘裡，監控有沒有異常。", "next": "hypothesis_monitor", "set_decision": {"ajie_hypothesis": "monitor", "ajie_hypothesis_status": "pending"}},
				{"text": "先保存掃描，稍後再想。", "next": "end"}
			], "next": "end"},
			{"label": "hypothesis_terminal", "speaker": "kai", "text": "阿傑，這個編號。收銀機裡還查得到嗎？", "next": "end"},
			{"label": "hypothesis_witness", "speaker": "kai", "text": "（照片拍得到包廂，拍不到結帳的時間。先查帳，再問他。）", "next": "end"},
			{"label": "hypothesis_monitor", "speaker": "kai", "text": "（要是有人動過監控，後室應該留得下痕跡。先查清楚收據這七分鐘。）", "next": "end"}
		],
		"ch1_ajie_terminal_check": [
			{"speaker": "ajie", "text": "喏，機器轉過來了。斷線、重送，都在這一欄。紙上哪印得下這些。"},
			{"speaker": "narrator", "text": "你把收據貼在螢幕邊，逐位比對交易編號。同一筆帳：結帳成功，斷線，重送。七分鐘後才印出來。紀錄裡沒有客人的姓名。"},
			{"speaker": "kai", "text": "（錢先結了，紙卻晚了七分鐘。）", "choices": [
				{"text": "確認終端重送；身份仍待查。", "next": "terminal_confirm", "set_flag": "ajie_terminal_verified", "set_decision": {"ajie_verification_source": "terminal"}},
				{"text": "筆記假設：七分鐘能證明他認得那人。", "next": "terminal_overreach", "requires_evidence": "stranger_photo"},
				{"text": "先不下結論，回去重看收據。", "next": "end"}
			], "next": "end"},
			{"label": "terminal_confirm", "speaker": "narrator", "requires_decisions": {"ajie_hypothesis": "terminal"}, "text": "你在「終端延遲」旁打了勾，把收據和原始紀錄放在一起。那七分鐘就在這幾行重送紀錄裡。"},
			{"speaker": "narrator", "requires_decisions": {"ajie_hypothesis": "none"}, "text": "你記下重送的起迄時間，把原始紀錄和收據放在一起。來客姓名那一欄，仍舊空著。"},
			{"speaker": "kai", "requires_decisions": {"ajie_hypothesis": "witness"}, "text": "（先怪到他頭上了。這七分鐘，機器已經交代清楚。至於那晚他看見什麼，還得問。）"},
			{"speaker": "kai", "requires_decisions": {"ajie_hypothesis": "monitor"}, "text": "（是重送。我把兩件事扯在一起了。監控得另查後室的紀錄。）"},
			{"speaker": "kai", "requires_missing_evidence": "stranger_photo", "text": "（帳對上了。把收據拿給阿傑，問問他還記不記得浩然。）", "next": "end"},
			{"speaker": "narrator", "text": "你把包廂照片調回螢幕上。阿傑放下了手裡的杯子。", "next": "end"},
			{"label": "terminal_overreach", "speaker": "kai", "text": "（等等。哪一行寫了他認得那個人？只有編號和時間。我想得太快了。）", "next": "end"}
		],
		"ch1_ajie_statement_check": [
			{"speaker": "kai", "text": "帳對上了。阿傑，還有件事想問你。", "requires_flag": "ajie_terminal_verified"},
			{"speaker": "ajie", "mood": "nervous", "text": "能不能把那隻眼睛關了？你拿它照著我，還嫌我心跳快。問吧。", "requires_flag": "ajie_terminal_verified", "requires_missing_flags": ["ajie_statement_resolved"], "choices": [
				{"text": "讓他核對時間，不逼他認人。", "next": "statement_voluntary", "set_flag": "ajie_statement_resolved", "set_decision": {"ajie_statement": "voluntary"}, "affinity": {"ajie": 2}},
				{"text": "逼他指認（不可靠，留下施壓紀錄，本章可更正）。", "next": "statement_coerced", "requires_evidence": "stranger_photo", "requires_flag": "ajie_terminal_verified", "set_flag": "ajie_statement_resolved", "set_decision": {"ajie_statement": "coerced", "interrogation_pressure_ajie": 80}, "affinity": {"ajie": -2}},
				{"text": "只留時間差，不使用他的證詞。", "next": "statement_withheld", "set_flag": "ajie_statement_resolved", "set_decision": {"ajie_statement": "withheld"}},
				{"text": "先保存掃描，稍後再問。", "next": "end"}
			], "next": "end"},
			{"label": "statement_voluntary", "speaker": "narrator", "text": "阿傑把錄音鍵按掉。你以為他反悔了，他卻拿起筆，把「認出」那一格劃掉。"},
			{"speaker": "ajie", "mood": "cooperative", "text": "斷線重送，七分鐘。這個我能作證。要拿出去，你怎麼問的也一起放，別到時候變成我認出了誰。"},
			{"speaker": "kai", "text": "你劃掉的地方也留著。這份給你。"},
			{"speaker": "ajie", "requires_flag": "bar_access_done", "text": "那孩子拿到的扣薪單，上頭連個能讓他改字的地方都沒有。……這張我收著。"},
			{"speaker": "narrator", "text": "他把兩張紙對著燈照了照。確認每一筆都一樣，才在兩張紙上簽了名，又按下錄音鍵。", "set_flag": "ajie_kept_copy", "next": "end"},
			{"label": "statement_coerced", "speaker": "narrator", "text": "你把自己猜的名字寫在紙上，推到阿傑面前。"},
			{"speaker": "kai", "text": "把「見過」改成「認得」。照著這張紙念。"},
			{"speaker": "ajie", "mood": "angry", "text": "行，名字照你的意思報了。滿意了？我連他的臉都沒見著。你要拿這段出去，剛才怎麼逼我的，也給我放進去。", "next": "end"},
			{"label": "statement_withheld", "speaker": "kai", "text": "今天就到這。我留一份機器紀錄，不把你列成證人。", "next": "end"}
		],
		"ch1_ajie_retraction": [
			{"speaker": "ajie", "mood": "suspicious", "text": "現在肯把那個名字撤掉了？好。可你怎麼逼我說的，得留著。還有，別指望我再替你作證。", "choices": [
				{"text": "撤回指認，保留施壓經過。", "next": "statement_retracted", "set_flag": "ajie_statement_retracted", "affinity": {"ajie": 1}},
				{"text": "先不更正。", "next": "end"}
			], "next": "end"},
			{"label": "statement_retracted", "speaker": "kai", "text": "好。我在原紀錄後面加上更正，那個名字不再用了。逼你開口的事，我會交代。", "next": "end"}
		],
		"ch2_eye_market_claim": [
			{"speaker": "kai", "text": "附頁上是面具商人的簽章。蛇女，今天這份你替他談？我把酒吧那枚晶片的事另外記。", "set_flag": "eye_market_claim_scanned"},
			{"speaker": "snake", "mood": "serious", "requires_decisions": {"memory_trade_method": "buy"}, "text": "你買過他的樣本，下次拿到線索，就得先讓他出價。不放心？把不能碰的寫進附頁。或者給他一份受害者的聯絡路由，這筆帳就結了。"},
			{"speaker": "snake", "mood": "default", "requires_decisions": {"memory_trade_method": "intrude"}, "text": "你闖進去拿的，沒簽買賣。裝置碼他們留著，帳不能因此算到你頭上。今天這張，你可以不接。"},
			{"speaker": "snake", "mood": "default", "requires_decisions": {"memory_trade_method": "refuse"}, "text": "上回沒買，當然不欠。今天另談：下份非人身線索先讓市場報價。或者，你給一份聯絡路由，我替你排企業承包的照護預約，往前排。"},
			{
				"speaker": "snake", "mood": "serious", "text": "附頁談好，我給回執。路由交出去，市場就找得到那些人，這個你想清楚。不簽也行，舊帳有多少，還是多少。", "next": "end",
				"choices": [
					{"text": "只給非人身線索的優先報價權。", "next": "claim_bounded", "set_flag": "market_claim_resolved", "set_decision": {"market_claim_resolution": "bounded"}},
					{"text": "交出聯絡路由，結清或換預約，留下外流紀錄。", "next": "claim_pledge", "requires_evidence": "victim_list", "set_flags": ["market_claim_resolved", "market_claim_pledged"], "set_decision": {"market_claim_resolution": "pledge"}, "affinity": {"snake": 2, "hao_ran": -2}},
					{"text": "只出示匿名對照條，先探口風，不送出路由。", "next": "claim_code_only", "requires_flag": "code_strip_done"},
					{"text": "拒絕；舊債若存在就繼續保留。", "next": "claim_refuse", "set_flag": "market_claim_resolved", "set_decision": {"market_claim_resolution": "refuse"}},
					{"text": "保存簽署核對，暫不答覆。", "next": "end"}
				]
			},
			{"label": "claim_bounded", "speaker": "snake", "mood": "serious", "text": "姓名、住處、私人記憶，都劃掉。剩下的先報價，你還能不賣。買樣本欠的那筆若還在，就照這個範圍算。回執收好，往後有人拿照護跟你談沉默，你就拿它去談獨立接手。", "next": "end"},
			{"speaker": "narrator", "text": "你把聯絡路由傳了出去。跳出兩封回信，一封確認有人能依表找到受害者，另一封蓋著商人的戳。", "label": "claim_pledge"},
			{"speaker": "snake", "text": "樣本的優先報價權，結清了。你把這張回執收好。至於已經給出去的聯絡方式，我收不回來。", "requires_decisions": {"memory_trade_method": "buy"}, "next": "end"},
			{"speaker": "snake", "text": "照護預約往前排了。那些人的聯絡方式已經進了市場，你得跟他們解釋。", "next": "end"},
			{"label": "claim_refuse", "speaker": "snake", "mood": "default", "text": "好，這張作廢。樣本的舊帳照舊，沒買過就別管它。獨立照護的回執，我也就不給你了。", "next": "end"},
			{"speaker": "snake", "text": "給人家自己回撥的號碼？你這個，陳醫師會收。市場要的是能主動找到人的路由。這張我還你，帳照舊，預約也不會往前排。", "label": "claim_code_only", "set_flag": "claim_code_tried", "next": "end"}
		],
		"ch2_eye_unsent_backup": [
			{"speaker": "kid", "mood": "serious", "text": "用浩然日記的時間，對照你帶來的原始備份提示。我從網咖開啟那份離線映像，原始檔仍保留在你帶來的封存資料裡。"},
			{"speaker": "kai", "text": "鷹眼拆開了未寄出的封包標頭：家用修復片段、實驗摘要、追蹤路由分成三份。這能辨認用途，不能代替浩然同意我們讀內容。", "set_flag": "eye_backup_scanned"},
			{"speaker": "kid", "mood": "serious", "text": "實驗室的隔離程序要另外查。這份私人的聲音也許能幫上以後，但現在該先想好怎麼保管。", "choices": [
				{"text": "密封保存，救出浩然後讓他決定。", "next": "backup_sealed", "set_flag": "backup_handling_resolved", "set_decision": {"backup_handling": "sealed"}},
				{"text": "先複製私人內容，之後再告知。", "next": "backup_copied", "set_flag": "backup_handling_resolved", "set_decision": {"backup_handling": "copied"}, "affinity": {"hao_ran": -2}},
				{"text": "刪除本地快取，只留案件摘要。", "next": "backup_discarded", "set_flag": "backup_handling_resolved", "set_decision": {"backup_handling": "discarded"}},
				{"text": "先保存標頭核對，暫不處置。", "next": "end"}
			], "next": "end"},
			{"label": "backup_sealed", "speaker": "kid", "mood": "default", "text": "校驗值和封存時間記好了。救出他後，你可以在實驗室的離線通訊端詢問本人，不能在這裡替他簽名。", "next": "end"},
			{"label": "backup_copied", "speaker": "narrator", "text": "複製紀錄留下你的裝置簽章。裡面有浩然尚未寄給姐姐的聲音，你停止播放。之後可以交還並刪除副本，但不能把這次未經同意的複製抹掉。", "next": "end"},
			{"label": "backup_discarded", "speaker": "kid", "mood": "serious", "text": "本地私人快取刪除了，案件摘要仍在。你保住隱私，也放棄了這份可供後續修復的片段；救援照既有程序進行。", "next": "end"}
		],
		"ch3_backup_permission": [
			{"speaker": "hao_ran", "mood": "dazed", "text": "我在避難間聽得見。那份沒寄出的東西……你怎麼處理了？"},
			{"speaker": "hao_ran", "mood": "hopeful", "requires_decisions": {"backup_handling": "sealed"}, "text": "謝謝你沒替我打開。我願意讓陳醫師只看家用修復片段，不准拿去公開，也不保證我想起來會比較好。或者先把封存檔還我，我改天再決定。"},
			{"speaker": "hao_ran", "mood": "confused", "requires_decisions": {"backup_handling": "copied"}, "text": "你先聽過了，現在才問我。把檔案還我，刪掉你留的副本；我暫時不授權你把它交給任何醫師。"},
			{"speaker": "hao_ran", "mood": "dazed", "requires_decisions": {"backup_handling": "discarded"}, "text": "既然私人快取已經刪了，就不要說還能交回來。我們從現在能留下的紀錄開始，先照顧好今天。"},
			{"speaker": "kai", "text": "聽清楚了。怎麼保管，照你的意思辦。", "choices": [
				{"text": "依本人同意，交給陳醫師限用途照護。", "next": "custody_clinic", "requires_decisions": {"backup_handling": "sealed"}, "set_flag": "backup_custody_resolved", "set_decision": {"backup_custody": "clinic"}, "affinity": {"hao_ran": 2}},
				{"text": "將密封備份交還本人。", "next": "custody_owner", "requires_decisions": {"backup_handling": "sealed"}, "set_flag": "backup_custody_resolved", "set_decision": {"backup_custody": "owner"}},
				{"text": "承認越界，交還並刪除私留副本。", "next": "custody_owner", "requires_decisions": {"backup_handling": "copied"}, "set_flags": ["backup_custody_resolved", "backup_copy_deleted"], "set_decision": {"backup_custody": "owner"}},
				{"text": "坦白已刪除，改留往後的照護紀錄。", "next": "custody_absent", "requires_decisions": {"backup_handling": "discarded"}, "set_flag": "backup_custody_resolved", "set_decision": {"backup_custody": "absent"}},
				{"text": "先停在這裡，稍後再談。", "next": "end"}
			], "next": "end"},
			{"label": "custody_clinic", "speaker": "hao_ran", "mood": "hopeful", "text": "授權只到家用修復片段，每次使用先問我。我也可以叫停。這樣我才知道，那段聲音還是我的。", "next": "end"},
			{"label": "custody_owner", "speaker": "hao_ran", "mood": "dazed", "text": "檔案留在我手上，今天不打開。至於案件要不要作證，我會另外回答；保管備份不是作證同意。", "next": "end"},
			{"label": "custody_absent", "speaker": "kai", "text": "那就從今天記。下次要留什麼，我先問你。", "next": "end"}
		],
		"ch3_grey_care_terms": [
			{"speaker": "snake", "mood": "serious", "text": "若你最後選擇沉默換照護，先談清楚誰能控制回診。條款現在可以準備，到屋頂作最後決定才生效；你仍能選公開或恢復記憶。", "choices": [
				{"text": "用限制追討回執，談獨立醫療安排。", "next": "care_independent", "requires_decisions": {"market_claim_resolution": "bounded"}, "set_flag": "grey_care_terms_resolved", "set_decision": {"grey_care_terms": "independent"}},
				{"text": "接受企業承包照護及回診限制。", "next": "care_corporate", "set_flag": "grey_care_terms_resolved", "set_decision": {"grey_care_terms": "corporate"}},
				{"text": "先不準備交易條款。", "next": "end"}
			], "next": "end"},
			{"label": "care_independent", "speaker": "snake", "mood": "default", "text": "對方接受第三方保管照護經費，企業不能靠停診追回你的證詞。但交易依然要你交出核心證據並保持沉默，不能把這叫正義。", "next": "end"},
			{"label": "care_corporate", "speaker": "snake", "mood": "serious", "text": "回診由企業指定，失聯就中止補助。保障先到手，浩然的照護也因此多了一條企業能拉動的線。", "next": "end"}
		],
		# ============================================
		# CHAPTER 1: 失蹤的記憶
		# ============================================

		# --- Opening: Mei Ling visits the office ---
		"ch1_mei_ling_intro": [
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"show_cg": "cg_kai_office_prologue",
				"text": "你叫凱·川崎，靠接委託維生。雨打在辦公室的窗上。牆上還掛著你在正和科技擔任安全調查員時的識別證，你一直沒把它取下來。"
			},
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "上一件案子的仿生寵物找回來了，尾款拖了三週。客戶肯回覆的只有一句「前企業狗」。你把催款訊息又發了一遍。"
			},
			{
				"speaker": "kai", "name": "凱", "mood": "thoughtful", "portrait_side": "right",
				"text": "（義眼又在響。這次維修費，得等那筆尾款了。）"
			},
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "你把舊案照片翻過去，騰出桌面。關抽屜時，藥瓶撞了一下義眼維護盒。"
			},
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "門響了兩下。你還沒應聲，第三下已經落下來。門外的女人把濕透的袖口攥在手裡，見你開門才鬆開。"
			},
			{
				"speaker": "mei_ling", "name": "林美玲", "mood": "worried", "portrait_side": "left",
				"clear_cg": true,
				"text": "凱·川崎先生？我弟弟林浩然，三天沒消息了。我在舊城警署等了四個小時，他們還是叫我回家。你這裡……還接委託嗎？"
			},
			{"speaker": "kai", "text": "椅子上那疊放地上就好。妳先坐。", "choices": [
				{"text": "妳慢慢說。他平常在哪裡工作？", "next": "mei_ling_case_intro", "affinity": {"mei_ling": 1}},
				{"text": "三天沒回家，就能確定他失蹤了？", "next": "mei_ling_prove_case", "affinity": {"mei_ling": -1}},
				{"text": "我的名字，誰給妳的？", "next": "mei_ling_found_kai"}
			]},
			{"label": "mei_ling_case_intro", "speaker": "mei_ling", "text": "他在東區開了間工作室，叫永恆記憶。忙起來會睡在店裡，可他一定會打電話。", "next": "mei_ling_call"},
			{"label": "mei_ling_prove_case", "speaker": "mei_ling", "mood": "worried", "text": "警察也這樣問。那天我等到天亮。不是等他回家，是等他打電話。", "next": "mei_ling_call"},
			{"label": "mei_ling_found_kai", "speaker": "mei_ling", "mood": "nervous", "text": "浩然。紙條一直壓在電話底下。以前我嫌它礙事，差一點就扔了。"},
			{"label": "mei_ling_call", "speaker": "mei_ling", "text": "每天十一點，他都打來問我吃藥了沒，窗邊那盞燈關了沒。那晚電話響了一聲就斷了。我再打，他就沒接。"},
			{"speaker": "mei_ling", "text": "他交代過，萬一出事就找你。說你以前在正和做過，看得懂他修的那些記憶。", "evidence_source": "美玲交付", "give_evidence": "commission_letter"},
			{"speaker": "kai", "mood": "thoughtful", "text": "他沒來找過我。倒把名字留給妳了。", "choices": [
				{"text": "他最後幾天有什麼反常的地方？", "next": "mei_ling_abnormal"},
				{"text": "他的工作室在哪？", "next": "mei_ling_workshop"},
				{"text": "妳就這麼信得過我？", "next": "mei_ling_trust_test"}
			]},
			{"label": "mei_ling_abnormal", "speaker": "mei_ling", "mood": "nervous", "text": "常常半夜出門，問就說加班。連家裡那台舊播放器都鎖進房間，還叫我別碰。", "set_flag": "knows_hao_ran_abnormal"},
			{"speaker": "mei_ling", "text": "還有這張收據。深淵酒吧……他連過生日都嫌外面吵，只肯在家吃飯。", "choices": [
				{"text": "好，這件事交給我。", "next": "mei_ling_accept", "affinity": {"mei_ling": 1}},
				{"text": "先給我他的工作室地址。", "next": "mei_ling_workshop"}
			]},
			{"label": "mei_ling_workshop", "speaker": "mei_ling", "text": "東區第七街，地下層。地址寫在工作證背面。那裡我沒有鑰匙。", "next": "mei_ling_accept"},
			{"label": "mei_ling_trust_test", "speaker": "mei_ling", "mood": "nervous", "text": "我不知道。浩然說過，你恨正和，但不會拿來求你的人去換錢。我現在也只能信他。", "set_flag": "mei_ling_vouched"},
			{"speaker": "kai", "mood": "thoughtful", "text": "這話倒很少聽。"},
			{"label": "mei_ling_accept", "speaker": "kai", "text": "我去找他。這幾天有人來拿他的東西，先打給我。", "evidence_source": "美玲交付", "give_evidence": "work_id", "set_flags": ["knows_workshop_location", "accepted_case"]},
			{"speaker": "narrator", "text": "美玲把深淵酒吧的收據推到你面前，指尖壓著紙角。等你拿出委託袋，她才鬆手，讓你把它和工作證一起收進去。", "evidence_source": "美玲交付", "give_evidence": "abyss_receipt"},
			{"speaker": "mei_ling", "mood": "relieved", "text": "謝謝。要是找到他，先讓他打個電話給我。說一句也好。"}
		],

		# --- Mei Ling's apartment: eagle-eye foreshadowing ---
		"ch1_kai_eye_glitch_scan": [
			{"speaker": "narrator", "requires_evidences": ["broken_memory_player", "kai_eye_glitch_log"], "text": "你把接頭擱在床沿，翻出上次留下的錯誤紀錄。"},
			{"speaker": "kai", "requires_evidences": ["broken_memory_player", "kai_eye_glitch_log"], "requires_flag": "clinic_eye_warning_seen", "text": "（陳醫師說，別一個人做校正。這回就讓它斷著。）"},
			{"speaker": "kai", "requires_evidences": ["broken_memory_player", "kai_eye_glitch_log"], "requires_flag": "dr_chen_warned_eye_backdoor", "requires_missing_flags": ["clinic_eye_warning_seen"], "text": "（陳醫師在電話裡要我拔線。下次要接，得先讓他看過。）"},
			{"speaker": "kai", "requires_evidences": ["broken_memory_player", "kai_eye_glitch_log"], "requires_flag": "card_read_kai_eye_glitch_log", "text": "（手動喚醒。偏偏該寫名字的地方，什麼也沒留。）", "next": "end"},
			{"speaker": "kai", "requires_evidences": ["broken_memory_player", "kai_eye_glitch_log"], "text": "（那條走廊只閃了一下。我還記得，燈白得刺眼。）", "next": "end"},
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"show_item": "broken_memory_player",
				"text": "浩然房間的床邊放著一台被拆開的家用記憶播放器。外殼被撬開，內部的保固封條早就失效。"
			},
			{
				"speaker": "kai", "name": "凱", "mood": "thoughtful", "portrait_side": "right",
				"text": "這不是普通維修。有人把家用播放器改成了記憶編碼讀取器。",
				"evidence_source": "床邊的記憶播放器", "give_evidence": "broken_memory_player",
				"set_flag": "found_broken_memory_player"
			},
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"show_cg": "cg_kai_eye_glitch", "player_returns_signal": true,
				"text": "你才把視線移到接口，播放器就向義眼送回一串訊號。畫面閃過雨夜、白色實驗燈，還有一條你不記得的地下走廊。"
			},
			{
				"speaker": "kai", "name": "凱", "mood": "surprised", "portrait_side": "right",
				"text": "等等。我還沒讀完。它怎麼先呼叫了我的鷹眼？",
				"evidence_source": "凱的義眼與播放器握手時自動記錄", "give_evidence": "kai_eye_glitch_log", "kai_observation": "player_feedback",
				"set_flag": "kai_eye_glitch_seen"
			},
			{
				"speaker": "mei_ling", "name": "林美玲", "mood": "frightened", "portrait_side": "left",
				"clear_cg": true,
				"text": "浩然說那台播放器壞了，叫我不要碰。他還說……如果有一天有人問起，就說他從沒修過它。"
			},
			{
				"speaker": "kai", "name": "凱", "mood": "serious", "portrait_side": "right",
				"text": "得把這段錯誤紀錄跟工作室的設備對一下。"
			}
		],

		"ch1_compare_call_and_camera": [
			{"speaker": "narrator", "text": "你在窗口攤開兩份紀錄。照紙上的時間，電話先斷，街口的鏡頭才黑。通話經過警署附近的公共節點，沒有留下分機號碼。"},
			{"speaker": "kai", "text": "電話是十一點整。街口是十一點零四。照表上看，中間隔了四分鐘。"},
			{"speaker": "kai", "text": "兩邊的鐘準不準？我要查這四分鐘的原檔，還有誰保管它。", "set_flag": "call_nodes_compared"}
		],
		"ch1_letter_pressure": [
			{"speaker": "narrator", "text": "你翻到那行劃掉的字。「浩然在替非法客戶修記憶。」美玲正背對著你洗杯子。", "choices": [
				{"text": "把信翻面。「妳慢慢說，我聽。」", "next": "letter_listen", "set_flag": "letter_pressure_done", "set_decision": {"letter_response": "listen"}},
				{"text": "「妳還有多少事沒告訴我？」", "next": "letter_press", "set_flag": "letter_pressure_done", "set_decision": {"letter_response": "press"}},
				{"text": "「那些客戶，妳見過嗎？」", "next": "letter_clients", "set_flag": "letter_pressure_done", "set_decision": {"letter_response": "clients"}},
				{"text": "把信收好，讓她自己決定要不要說。", "next": "letter_silent", "set_flag": "letter_pressure_done", "set_decision": {"letter_response": "silent"}}
			]},
			{"label": "letter_listen", "speaker": "mei_ling", "text": "你看出來了？那一行我寫了三次。最後想想，還是劃掉了。"},
			{"speaker": "kai", "text": "怕我不接？"},
			{"speaker": "mei_ling", "mood": "worried", "text": "我在警署等了四個鐘頭。你要是也把信推回來，我今晚還能去哪裡？"},
			{"speaker": "mei_ling", "requires_evidence": "broken_memory_player", "text": "你也看過他改的機器了。現在還肯找他嗎？"},
			{"speaker": "mei_ling", "requires_missing_evidence": "broken_memory_player", "requires_missing_flags": ["knows_hao_ran_abnormal"], "text": "接了這些活以後，連家裡的播放器他都收進房間了。你去看看吧。"},
			{"speaker": "kai", "text": "我答應過妳了。寫不寫那行，我都會繼續找。", "next": "end"},
			{"label": "letter_press", "speaker": "narrator", "text": "水龍頭關了。她背對你，把同一只杯子擦了兩遍。"},
			{"speaker": "mei_ling", "mood": "nervous", "text": "他接了不能開收據的活。我知道的就這麼多。要我也簽個名嗎？", "next": "end"},
			{"label": "letter_clients", "speaker": "mei_ling", "text": "沒見過。電話我倒是接過一次。那人一聽是我，就問「這支也能留言嗎？」"},
			{"speaker": "kai", "requires_evidence": "comm_recording", "text": "（工作室那段斷掉的留言，是同一個人嗎？）", "next": "end"},
			{"speaker": "kai", "text": "（去工作室看看，終端裡還有沒有留言。）", "next": "end"},
			{"label": "letter_silent", "speaker": "narrator", "text": "你把信收進委託袋。美玲端來兩杯水，問你要不要加冰。那一行字，你沒問出口。"}
		],

		"ch1_birthday_light": [
			{"speaker": "kai", "text": "蠟燭旁邊有一格白光。你們那天有開別的燈嗎？"},
			{"speaker": "mei_ling", "text": "餐桌那盞燈一直是黃的。我記得他拿手護著火。你要問我那格白光是哪來的，我真的答不出來。"},
			{"speaker": "kai", "requires_flag": "patient_symptoms_done", "text": "（差點就把陳醫師說的手術燈也問出口了。）"},
			{"speaker": "narrator", "text": "畫面停著。喇叭裡傳來兩聲輕響。美玲的指節也在桌沿敲了兩下。"},
			{"speaker": "mei_ling", "mood": "nervous", "requires_decisions": {"letter_response": "press"}, "text": "這個也要寫進去嗎？跟他的客人沒關係。"},
			{"speaker": "kai", "requires_decisions": {"letter_response": "press"}, "text": "我把筆收起來。剛才那封信，我問得太急了。"},
			{"speaker": "mei_ling", "requires_decisions": {"letter_response": "listen"}, "text": "你剛才說你會聽。那……陪我聽一下這裡。"},
			{"speaker": "mei_ling", "text": "每年唱到我名字前，他都敲兩下，等我自己唱。我嫌他走音，他就把最難唱的那句留給我。"},
			{"speaker": "mei_ling", "mood": "worried", "text": "昨天我也試了一次。敲完才想起來，對面沒人。"},
			{"speaker": "narrator", "text": "等她把那句唱完，你才在白光旁註明「來源未明」。", "set_flag": "birthday_light_discussed"}
		],
		"ch1_family_memory_clip": [
			{"speaker": "narrator", "dialogue_bgm": "birthday", "requires_evidence": "family_memory_clip", "text": "這次，美玲自己把畫面倒回浩然唱歌的地方。"},
			{"speaker": "mei_ling", "requires_evidence": "family_memory_clip", "requires_flag": "birthday_light_discussed", "text": "停在這裡。你看，他怕火熄掉，手一直沒放下來。", "next": "end"},
			{"speaker": "kai", "requires_evidence": "family_memory_clip", "requires_flag": "card_read_family_memory_clip", "text": "（白光只佔一格。等歌唱完，再問她那晚開了哪盞燈。）", "next": "end"},
			{"speaker": "narrator", "requires_evidence": "family_memory_clip", "text": "快唱到她名字時，美玲也跟著輕輕哼了兩句。", "next": "end"},
			{"speaker": "narrator", "text": "播放器的私人槽裡有一段沒取名字的錄影。窗外下著雨。浩然把蠟燭移到美玲面前，手還留在畫面裡。"},
			{"speaker": "mei_ling", "text": "那是我生日。他買了蛋糕，還特地拐去巷口，挑一間蠟燭不用錢的店。"},
			{"speaker": "narrator", "text": "美玲笑了一下。畫面卡住，雨還在下。"},
			{"speaker": "mei_ling", "mood": "worried", "text": "我那天還嫌他小氣。明明一直說備份太貴，結果……他把這頓飯留了下來。"},
			{"speaker": "narrator", "text": "你把影像往回拉。邊緣閃過一行維修註記。「如果我回不來，別讓美玲交出原始備份。」", "evidence_source": "家庭播放器的晚餐備份", "give_evidence": "family_memory_clip", "set_flag": "found_family_memory_clip"},
			{"speaker": "kai", "text": "這行字，妳以前看過嗎？"},
			{"speaker": "mei_ling", "mood": "nervous", "text": "沒有。可以再退一點嗎？我想聽他唱完。", "set_flag": "mei_ling_trust_opened"},
			{"speaker": "narrator", "text": "你把進度拉回蠟燭亮起來的地方。"},
			{"speaker": "kai", "requires_evidence": "broken_memory_player", "text": "（同一台機器。這段留給她，那條走廊呢？）"},
			{"speaker": "kai", "requires_missing_evidence": "broken_memory_player", "text": "（等她看完，我得仔細檢查這台播放器。）"}
		],

		"ch1_hao_ran_drawer_search": [
			{"speaker": "narrator", "requires_evidence": "hao_ran_drawer_note", "text": "抽屜底下只剩一小塊膠痕。你攤開收好的便條，末行寫著「原始備份的標籤放回相簿」。", "next": "end"},
			{"speaker": "narrator", "text": "抽屜上了鎖。往外拉，只有半寸的空隙。"},
			{"speaker": "mei_ling", "text": "別扯。你摸摸底下。他以前連零用錢都藏在那裡。"},
			{"speaker": "narrator", "text": "一角膠帶黏上你的指尖。你從抽屜底下揭出一張維修便條。"},
			{"speaker": "narrator", "text": "「播放器校正失敗。別重啟，別連網。原始備份的標籤放回相簿。」", "evidence_source": "浩然房間上鎖的抽屜底面", "give_evidence": "hao_ran_drawer_note", "set_flag": "found_hao_ran_drawer_note"},
			{"speaker": "mei_ling", "mood": "worried", "text": "家裡只有一本相簿。我拿給你。"}
		],

		"ch1_original_backup_album": [
			{"speaker": "narrator", "requires_evidence": "original_backup_hint", "requires_flag": "album_reassured", "text": "美玲替你按住翹起的照片。這次，她自己翻到封底，把標籤指給你看。", "next": "end"},
			{"speaker": "narrator", "requires_evidence": "original_backup_hint", "requires_flag": "album_cautious", "text": "美玲把相簿放在桌上，等你說要看哪一頁。你重新核對了一遍封底的標籤。", "next": "end"},
			{"speaker": "narrator", "requires_evidence": "original_backup_hint", "text": "封底的標籤還在。上面只有一串像座標的雜訊。", "next": "end"},
			{"speaker": "narrator", "text": "相簿的書背已經磨白。封底夾層嵌著一枚近乎透明的備份標籤。"},
			{"speaker": "mei_ling", "text": "媽媽留下來的。浩然一直笑我念舊，搬了三次家都捨不得丟。"},
			{"speaker": "kai", "text": "那他倒是挑對地方了。"},
			{"speaker": "mei_ling", "mood": "nervous", "text": "要是他真的在保護我的記憶……是我害他被盯上了嗎？", "choices": [
				{"text": "先陪她把相簿放好。", "next": "backup_reassure", "set_flag": "album_reassured", "affinity": {"mei_ling": 2}},
				{"text": "先問清楚相簿的事。", "next": "backup_cautious", "set_flag": "album_cautious", "affinity": {"mei_ling": 1}}
			]},
			{"label": "backup_reassure", "speaker": "kai", "text": "他知道妳會好好收著。換我，我也會交給妳。", "next": "backup_collected"},
			{"label": "backup_cautious", "speaker": "kai", "text": "還不知道他在躲誰。妳最後一次看見他翻這本，是哪天？"},
			{"speaker": "mei_ling", "text": "我沒看見他翻。那天早上我出門，書背是朝裡的。"},
			{"label": "backup_collected", "speaker": "narrator", "text": "你抄下標籤上的座標式雜訊。這裡沒有完整記憶，得找一台能讀它的設備。", "evidence_source": "家庭相簿夾層的備份標籤", "give_evidence": "original_backup_hint", "set_flag": "mei_ling_trust_deepened"}
		],

		"ch1_eleven_pm_call_log": [
			{"speaker": "kai", "requires_evidence": "eleven_pm_call_log", "requires_flag": "call_nodes_compared", "text": "（電話走的是警署附近的公共節點。照兩邊的鐘算，四分鐘後街口才斷訊。那段原檔，現在誰保管？）", "next": "end"},
			{"speaker": "kai", "requires_evidence": "eleven_pm_call_log", "requires_flag": "card_read_eleven_pm_call_log", "text": "（警署附近的公共節點，沒留分機號碼。誰都可能用過。）", "next": "end"},
			{"speaker": "narrator", "requires_evidence": "eleven_pm_call_log", "text": "十一點整，響了一聲。美玲把那通沒有號碼的來電留在最上面。", "next": "end"},
			{"speaker": "narrator", "text": "浩然失蹤那晚，十一點整。家用終端記下一通只響了一聲的來電。號碼欄是空的。"},
			{"speaker": "mei_ling", "mood": "nervous", "text": "我打回去的是他平常那支。"},
			{"speaker": "kai", "text": "沒顯示號碼，妳怎麼知道是他？"},
			{"speaker": "mei_ling", "text": "他跟我約好，旁邊有人盯著，不能開口，就讓它響一聲。"},
			{"speaker": "kai", "text": "那妳還打回去？"},
			{"speaker": "narrator", "text": "她把通話紀錄又滑回那一行。"},
			{"speaker": "mei_ling", "mood": "worried", "text": "那時候……我只想聽他說個喂。"},
			{"speaker": "narrator", "text": "你抄下來電時間。路由只剩一個公共節點，還得查它的位置。", "evidence_source": "美玲的家用通訊終端", "give_evidence": "eleven_pm_call_log", "set_flag": "found_eleven_pm_call_log"}
		],

		"ch1_queue_history": [
			{"speaker": "kai", "text": "她等了四小時。這三次轉窗，有哪一次見到了人？"},
			{"speaker": "narrator", "text": "你輸入取號時間。三欄依次亮起。受理機、分流機、原受理機。最後又跳回「請先取號」。", "set_flag": "queue_history_done"}
		],

		"ch1_report_code": [
			{"speaker": "kai", "text": "章底下這個企業風險碼，誰填的？"},
			{"speaker": "narrator", "text": "隔板裡的人把單子推了回來。「分類可以查。要查經手人，去市政檔案室調回執。」"},
			{"speaker": "kai", "requires_flag": "queue_history_done", "text": "三次轉窗都沒有人工簽收。這個碼，得再查是哪一步加的。"},
			{"speaker": "narrator", "text": "你把分類碼抄在單子背面。經手人那欄暫時留白。", "set_flag": "report_code_done"}
		],

		"ch1_old_city_police_outpost_enter": [
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "舊城警署的白燈亮得刺眼。你看著企業協調窗口連叫了三個號。失蹤通報那排椅子上，沒一個人站起來。"
			},
			{
				"speaker": "kai", "name": "凱", "mood": "default", "portrait_side": "right",
				"text": "美玲那天坐在哪兒？那兒連叫號的燈都看不見。"
			}
		],

		"ch1_old_city_queue_ticket": [
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "受理機旁的失物盒裡有張濕掉的號碼單。背面抄著浩然的工作室地址，最後那個「層」字跟委託信上一樣，歪到旁邊去了。"
			},
			{
				"speaker": "kai", "name": "凱", "mood": "serious", "portrait_side": "right",
				"text": "還看得出半個號碼。背面這排小字都泡開了。",
				"evidence_source": "受理機旁的失物盒", "give_evidence": "old_city_queue_ticket",
				"set_flag": "old_city_queue_ticket_found"
			}
		],

		"ch1_old_city_police_outpost": [
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "你在窗口按了兩次鈴。隔板後面傳來一聲「報案人姓名」。"
			},
			{
				"speaker": "kai", "name": "凱", "mood": "default", "portrait_side": "right",
				"text": "林美玲的報案紀錄在哪裡？"
			},
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "「成年人自願離開，暫不受理。」窗口吐出一張薄紙。你把紙斜過來，紅章底下還壓著一排細小的印痕。",
				"evidence_source": "報案窗口列印的退案單", "give_evidence": "rejected_missing_person_report",
				"set_flag": "police_report_seen"
			}
		],

		"ch1_street_camera_gap": [
			{"speaker": "kai", "requires_evidence": "street_camera_gap", "requires_flag": "two_sevens_compared", "text": "（23:04 到 23:11，街上沒畫面。吧台晚印的那張紙，我記在另一頁。）", "next": "end"},
			{"speaker": "kai", "requires_evidence": "street_camera_gap", "requires_flag": "call_nodes_compared", "text": "（23:04。比她家那聲電話晚四分鐘。要是鏡頭還開著，這條街上會有誰？）", "next": "end"},
			{"speaker": "narrator", "requires_evidence": "street_camera_gap", "text": "你拖動進度條。時間從 23:04 跳到 23:11。游標怎麼拖，都停不在中間。", "next": "end"},
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "東區街口的監控桿在雨裡發出低鳴。公共查詢端只顯示一行故障紀錄：23:04 到 23:11，整段街區同步掉線。"
			},
			{
				"speaker": "kai", "name": "凱", "mood": "thoughtful", "portrait_side": "right",
				"text": "七分鐘。連路口那支也沒拍到？"
			},
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "你逐支調出攝影機的狀態。最後一格，時間全都停在同一分鐘。",
				"evidence_source": "街口監控桿的公共查詢端", "give_evidence": "street_camera_gap",
				"set_flag": "street_camera_gap_found"
			}
		],

		# --- Abyss Bar ---
		"ch1_abyss_bar_enter": [
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "下到東區地下三層，深淵酒吧的低音已透過門板傳來。你推門進去，紫光裡浮著一層煙，近旁的客人把話壓低了。"
			},
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "阿傑站在吧台後擦杯子，手臂上的電路紋身隨動作一明一暗。他看了看你的義眼，才把杯子放下。"
			},
			{
				"speaker": "ajie", "name": "阿傑", "mood": "default", "portrait_side": "left",
				"text": "新面孔。喝點什麼？",
				"choices": [
					{"text": "來杯合成威士忌。順便問個人。", "next": "ajie_ask", "affinity": {"ajie": 1}},
					{"text": "我在找一個叫林浩然的人。", "next": "ajie_direct", "affinity": {"ajie": -1}},
					{"text": "先看看周圍。", "next": "end"}
				]
			},
			{
				"label": "ajie_ask",
				"speaker": "ajie", "name": "阿傑", "mood": "default", "portrait_side": "left",
				"text": "酒可以。人嘛，你先說名字。"
			},
			{
				"speaker": "kai", "name": "凱", "mood": "default", "portrait_side": "right",
				"text": "林浩然，修記憶的。三天前來過這裡，之後就沒消息了。",
				"choices": [
					{"text": "（出示收據）這是你們酒吧的收據。", "next": "ajie_receipt", "requires_evidence": "abyss_receipt"},
					{"text": "有沒有印象？", "next": "ajie_vague"}
				]
			},
			{
				"label": "ajie_direct",
				"speaker": "ajie", "name": "阿傑", "mood": "suspicious", "portrait_side": "left",
				"text": "這裡的規矩是先喝酒，再聊天。你是條子嗎？"
			},
			{
				"speaker": "kai", "name": "凱", "mood": "default", "portrait_side": "right",
				"text": "私家偵探。他姐姐委託我找人。",
				"choices": [
					{"text": "（出示收據）", "next": "ajie_receipt", "requires_evidence": "abyss_receipt"},
					{"text": "知道什麼就說吧。", "next": "ajie_vague"}
				]
			},
			{
				"label": "ajie_receipt",
				"speaker": "ajie", "name": "阿傑", "mood": "nervous", "portrait_side": "left",
				"text": "是這筆啊。來過，進了二號包廂。裡頭那位戴著全息面具，我哪認得。照片給你，能看清的也就這些。",
				"evidence_source": "阿傑提供的包廂照片", "give_evidence": "stranger_photo",
				"set_flag": "ajie_told_about_meeting",
				"next": "end"
			},
			{
				"label": "ajie_vague",
				"speaker": "ajie", "name": "阿傑", "mood": "default", "portrait_side": "left",
				"text": "每天來這裡的人太多了。記不清楚。"
			},
			{
				"speaker": "kai", "name": "凱", "mood": "default", "portrait_side": "right",
				"text": "（嘴倒是很緊。光報個名字，問不出來。）",
			}
		],

		"ch1_abyss_bar_backroom_enter": [
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "後室的門一關，前場只剩悶悶的低音。包廂門上的感應燈亮了又暗，你聽見阿傑在身後停下腳步。"
			},
			{
				"speaker": "ajie", "name": "阿傑", "mood": "nervous", "portrait_side": "left",
				"text": "紀錄在裡面。先說好，有人付過錢，讓監控慢幾分鐘。你看到時間不對，別說我沒提。"
			}
		],

		"ch1_abyss_backroom_investigation": [
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "阿傑把包廂紀錄推過來。你伸手去拿，他的指頭還壓在紙上，隔了一會兒才挪開。"
			},
			{
				"speaker": "ajie", "name": "阿傑", "mood": "nervous", "portrait_side": "left",
				"text": "二號包廂，那個戴面具的。付款只留一組臨時代碼。這種客人，你問名字，他下次就換一家喝。"
			},
			{
				"speaker": "kai", "name": "凱", "mood": "serious", "portrait_side": "right",
				"text": "這筆錢，連監控的時間也買得動？"
			},
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "阿傑沒答。付款人那一欄沒有姓名。下面另有一串預約碼，格式你在黑市見過。",
				"evidence_source": "酒吧包廂付款系統", "give_evidence": "masked_client_receipt",
				"set_flag": "masked_client_receipt_found"
			},
			{"speaker": "kai", "requires_evidence": "abyss_surveillance_delay_log", "text": "（清場三分鐘，誰付的錢還沒對上。我把兩份單子分開收好。）"},
			{"speaker": "kai", "requires_evidence": "kai_eye_glitch_log", "text": "（紙面反了一下光。我又看見那條走廊。眨眼的工夫，眼前只剩阿傑的指印。）"},
			{"speaker": "narrator", "requires_missing_evidence": "kai_eye_glitch_log", "text": "紙面白了一瞬。你用手遮住頭頂的燈，才看清最後一個字。"}
		],

		"ch1_abyss_surveillance_delay_log": [
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "後室監控終端還保留著一段無人認領的維護紀錄。浩然進入二號包廂後，附近三支鏡頭被手動延遲三分鐘，理由欄只剩「清場」。"
			},
			{
				"speaker": "ajie", "name": "阿傑", "mood": "nervous", "portrait_side": "left",
				"text": "我收過錢讓那一段安靜一點。這件事我認。但我沒收過錢，把一個發抖的小子送去死。"
			},
			{
				"speaker": "kai", "name": "凱", "mood": "serious", "portrait_side": "right",
				"text": "三支鏡頭，三分鐘。我把這份紀錄帶走。收的是誰的錢，還得往下查。",
				"evidence_source": "後室監控紀錄", "give_evidence": "abyss_surveillance_delay_log",
				"set_flag": "abyss_surveillance_delay_log_found"
			}
		],

		"ch1_snake_signature": [
			{"speaker": "kai", "text": "這枚晶片缺了一角。你們看中的，是外面那圈螺旋簽章？"},
			{"speaker": "snake", "requires_flag": "accepted_snake_deal", "text": "副本一送出去，他們先問簽章，連裡頭有幾段記憶都沒問。你說呢？"},
			{"speaker": "snake", "requires_flag": "rejected_snake_deal", "text": "沒拿你的副本，我就沒替你問價。倒是有人只收簽章，從來不買故事。"},
			{"speaker": "snake", "requires_missing_flags": ["accepted_snake_deal", "rejected_snake_deal"], "text": "少一角，裡面也許什麼都讀不到了。可只要有人認那個簽章，照樣能開價。"},
			{"speaker": "kai", "text": "（有人要的，可能是能替這枚晶片作保的人。）", "set_flag": "snake_signature_done"}
		],

		"ch1_snake_guarantee": [
			{"speaker": "narrator", "requires_flag": "snake_guarantee_heard", "text": "再坐下時，杯墊還壓在那支筆底下。蛇女把筆尖朝自己的方向轉了半圈，推過來。", "next": "guarantee_choose"},
			{"speaker": "kai", "text": "只認簽章就能開價。要是出了事，他們會說是誰替這枚晶片作保？"},
			{"speaker": "snake", "requires_flag": "accepted_snake_deal", "text": "你說「只取一份」，我聽見了。下一手拿到副本的人，可沒聽見。"},
			{"speaker": "snake", "requires_flag": "rejected_snake_deal", "text": "你沒給我副本。我這裡連貨號都沒有。可明天要是有人借你的名字做買賣，你打算上哪兒喊冤？"},
			{"speaker": "narrator", "text": "她翻過杯墊，在背面畫了兩格。左邊寫「見過」，右邊寫「作保」。接著把紙折起來。兩個格子透著光，剛好重疊。"},
			{"speaker": "kai", "text": "妳也簽過？"},
			{"speaker": "snake", "text": "……你聽過誰叫我的本名嗎？"},
			{"speaker": "narrator", "text": "她把杯墊攤平，拿拇指揉了揉那道摺痕。"},
			{"label": "guarantee_choose", "speaker": "snake", "set_flag": "snake_guarantee_heard", "text": "我能替你在這個櫃檯登記拒保。留真名，下一手就查得到。怕留名，我只替你聽一次風聲。出了這間店，誰也不用認帳。", "choices": [
				{"text": "寫下真名，留下拒保紀錄。市場會知道凱查過這枚晶片。", "next": "guarantee_named", "set_decision": {"snake_guarantee": "named"}, "set_flag": "snake_guarantee_resolved"},
				{"text": "不登記，只接一次私下回電。沒有能出示的回條。", "next": "guarantee_private", "set_decision": {"snake_guarantee": "private"}, "set_flag": "snake_guarantee_resolved"},
				{"text": "先收起筆，離開第一章前再決定。", "next": "end"}
			], "next": "end"},
			{"label": "guarantee_named", "speaker": "kai", "text": "凱·川崎。寫清楚，我看過這枚晶片。我沒替任何人擔保。"},
			{"speaker": "snake", "requires_flag": "accepted_snake_deal", "text": "回條送去比特風暴。能擋住這裡拿你作保的下一筆，流出去的那份我收不回來。", "next": "end"},
			{"speaker": "snake", "text": "我只登你的名字和簽章末碼。原件別拿出來。回條去比特風暴收。", "next": "end"},
			{"label": "guarantee_private", "speaker": "snake", "text": "去比特風暴等我。我先問你，杯墊上有幾格？"},
			{"speaker": "kai", "text": "兩格。"},
			{"speaker": "snake", "mood": "amused", "text": "記得把它攤平再答。還有，我不留聲音。"},
			{"speaker": "kai", "text": "好。到時候我關掉錄音。", "next": "end"}
		],

		"ch1_snake_data_chip_choice": [
			{"speaker": "kai", "requires_decisions": {"letter_response": "listen"}, "requires_missing_flags": ["snake_letter_recalled"], "text": "（她怕我把信推回去。現在，輪到我決定把什麼交給別人了。）", "set_flag": "snake_letter_recalled"},
			{"speaker": "kai", "requires_decisions": {"letter_response": "press"}, "requires_missing_flags": ["snake_letter_recalled"], "text": "（我逼她說清楚浩然替誰做事。輪到我，連這枚晶片會交給誰都答不出來。）", "set_flag": "snake_letter_recalled"},
			{"speaker": "kai", "requires_decisions": {"letter_response": "clients"}, "requires_missing_flags": ["snake_letter_recalled"], "text": "（美玲接過那個客人的電話。萬一晶片又回到那人手上呢？）", "set_flag": "snake_letter_recalled"},
			{"speaker": "kai", "requires_decisions": {"letter_response": "silent"}, "requires_missing_flags": ["snake_letter_recalled"], "text": "（信上那行字，我沒問她。這枚晶片裡會不會就有答案？）", "set_flag": "snake_letter_recalled"},
			{"speaker": "snake", "requires_flag": "snake_price_heard", "text": "還是那個價。一份副本，一張門票。", "next": "snake_decide"},
			{"speaker": "snake", "mood": "amused", "requires_flag": "snake_requested_data_chip", "text": "找到了？先別接讀取器。你上次說找到再談，我記得。"},
			{"speaker": "snake", "mood": "amused", "requires_flag": "snake_broker_met", "requires_missing_flags": ["snake_requested_data_chip", "snake_chip_first", "snake_left_early"], "text": "不是說不替我跑腿？坐吧。晶片還在你手上，肯坐下不算答應。"},
			{"speaker": "snake", "requires_flag": "snake_chip_first", "text": "晶片還收著？好，那就接著談。"},
			{"speaker": "snake", "requires_flag": "snake_left_early", "text": "上回你沒坐。這次帶了什麼？"},
			{"speaker": "narrator", "requires_missing_flags": ["snake_broker_met"], "text": "你把裂了角的晶片擱在杯墊上。戴蛇形面具的女人看了一眼，先把桌上的讀取器推回你這邊。"},
			{"speaker": "snake", "mood": "amused", "requires_missing_flags": ["snake_broker_met"], "text": "凱·川崎？叫我蛇女。少一角也有人買。放心，你點頭我才接。", "set_flags": ["snake_broker_met", "snake_chip_first"]},
			{"speaker": "snake", "text": "原件你留著。我取一份副本，替你弄到黑市拍賣的入口。回聲網路的東西在那裡轉手。"},
			{"speaker": "kai", "text": "副本會流到哪裡？"},
			{"speaker": "snake", "text": "我拿去問價。經過幾雙手，可就難說了。你不願意，現在就收回去。"},
			{"speaker": "kai", "requires_flag": "mei_ling_vouched", "text": "（「你不會拿來求你的人去換錢。」美玲交給我的收據還在口袋裡。）"},
			{"label": "snake_decide", "speaker": "snake", "text": "今天要我開機嗎？", "choices": [
				{"text": "「只取一份。」換拍賣入口，副本可能轉手並留下紀錄。", "next": "snake_trade_accept", "requires_missing_flags": ["rejected_snake_deal"], "set_flag": "accepted_snake_deal", "set_flags": ["snake_data_chip_choice_resolved"], "set_decision": {"accepted_snake_deal": true, "black_market_route_opened": true, "black_market_compromise_count": 1}, "affinity": {"snake": 2}},
				{"text": "「讀取器收起來。」不交副本，改查義眼來源。", "next": "snake_trade_reject", "requires_missing_flags": ["accepted_snake_deal"], "set_flag": "rejected_snake_deal", "set_flags": ["snake_data_chip_choice_resolved"], "set_decision": {"rejected_snake_deal": true, "clinic_route_opened": true}, "affinity": {"snake": -1}},
				{"text": "「少一角還能賣？」拿螺旋簽章問價。", "next": "snake_ask_signature", "requires_flag": "card_read_data_chip", "requires_missing_flags": ["snake_signature_done"]},
				{"text": "「先別開機。」之後再談，暫不選路。", "next": "end", "set_flag": "snake_price_heard"}
			]},
			{"label": "snake_ask_signature", "speaker": "kai", "text": "你們買的是外面那圈螺旋簽章？"},
			{"speaker": "snake", "mood": "amused", "text": "外行看裡面存了什麼，內行先看誰肯替它作保。你能讀到那一圈，進場就別急著報價。", "set_flag": "snake_signature_done", "next": "snake_decide"},
			{"label": "snake_trade_accept", "speaker": "snake", "mood": "amused", "text": "副本收到了。下一場交割前，邀請會送到你手上。進去先看貨，別一開口就找人。", "set_flag": "black_market_route_opened"},
			{"speaker": "snake", "requires_flag": "snake_signature_done", "text": "剛才問我誰替晶片作保？趁我還在，最好把這件事也講清楚。", "next": "end"},
			{"speaker": "narrator", "text": "她拔掉接線，把缺了一角的原件推還給你。", "next": "end"},
			{"label": "snake_trade_reject", "speaker": "snake", "text": "那就收好。你那隻眼睛，陳醫師倒是能看看。拍賣的入口，這次我就不替你安排了。", "set_flag": "clinic_route_opened"},
			{"speaker": "snake", "requires_flag": "snake_signature_done", "text": "知道問簽章，還肯把門票推回來。……想聽聽別人怎麼借名字作保，就再坐一會兒。"}
		],

		# --- Snake the information broker ---
		"ch1_snake_encounter": [
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "角落的女人戴著蛇形面具。你走近卡座，她把電子菸擱在杯墊旁，挪開對面的椅子。"
			},
			{
				"speaker": "snake", "name": "面具女子", "mood": "default", "portrait_side": "left",
				"text": "凱先生，坐。站在那裡，阿傑會以為我又替他攬客。"
			},
			{
				"speaker": "kai", "name": "凱", "mood": "default", "portrait_side": "right",
				"text": "你認識我？",
			},
			{
				"speaker": "snake", "name": "蛇女", "mood": "amused", "portrait_side": "left",
				"text": "凱·川崎。正和出來的，現在自己接案。你可以叫我蛇女。",
				"choices": [
					{"text": "你知道林浩然的事嗎？", "next": "snake_info"},
					{"text": "妳怎麼知道這些？", "next": "snake_intro"},
					{"text": "我沒興趣和情報販子聊天。", "next": "end", "set_flags": ["snake_broker_met", "snake_left_early"], "affinity": {"snake": -2}}
				]
			},
			{
				"label": "snake_intro",
				"speaker": "snake", "name": "蛇女", "mood": "default", "portrait_side": "left",
				"text": "我替人搭線，靠那點抽成過日子。哪天有客人來打聽你，我也得認得你的臉。"
			},
			{
				"label": "snake_info",
				"speaker": "snake", "name": "蛇女", "mood": "amused", "portrait_side": "left",
				"text": "浩然，那個記憶技師。最近市場多了一批貨，也許跟他有關。你別急著點頭，我還沒說價錢。",
				"choices": [
					{"text": "什麼商品？", "next": "snake_goods"},
					{"text": "直說吧，你要什麼交換條件？", "next": "snake_deal"}
				]
			},
			{"label": "snake_goods", "speaker": "snake", "text": "記憶。誰的，得進場才知道。"},
			{
				"label": "snake_deal",
				"speaker": "snake", "name": "蛇女", "mood": "default", "portrait_side": "left",
				"text": "他工作室裡有一枚加密晶片，我要看那個。你本來也得去找他，順路留意一下。拿到手，我們再談拍賣入口。",
				"choices": [
					{"text": "我會先找到晶片，再決定要不要交易。", "next": "snake_deal_accept", "set_flags": ["snake_broker_met", "snake_requested_data_chip"], "affinity": {"snake": 1}},
					{"text": "我不替情報販子跑腿。", "next": "snake_deal_reject", "set_flag": "snake_broker_met", "affinity": {"snake": -1}},
				]
			},
			{
				"label": "snake_deal_accept",
				"speaker": "snake", "name": "蛇女", "mood": "amused", "portrait_side": "left",
				"text": "好，只算你肯去找。東西拿回來以前，我不替你留入口，也不算你欠我的。",
				"next": "end"
			},
			{
				"label": "snake_deal_reject",
				"speaker": "snake", "name": "蛇女", "mood": "default", "portrait_side": "left",
				"text": "那真可惜。椅子不用替我推回來，等會兒還有人。真拿到晶片，再來也行。"
			}
		],

		"ch1_dr_chen_clinic_followup": [
			{"speaker": "narrator", "text": "陳醫師把檯燈壓低，讓你盯著他的指尖。"},
			{"speaker": "dr_chen", "text": "眼睛跟著走。別轉頭。碰到那台播放器的時候，你看見什麼？"},
			{"speaker": "kai", "text": "白燈，一條走廊。眨了一下眼就沒了。"},
			{"speaker": "dr_chen", "requires_missing_flags": ["dr_chen_warned_eye_backdoor"], "text": "正和早年的維修協定。舊款義眼閉著，外頭的機器也能把它叫醒。"},
			{"speaker": "dr_chen", "requires_flag": "dr_chen_warned_eye_backdoor", "text": "電話裡我只知道型號。現在看清楚了，那條維修通道真還開著。"},
			{"speaker": "dr_chen", "mood": "nervous", "text": "凱，這幾天別一個人做校正。萬一又有人從外面接進來，你自己未必察覺。"},
			{"speaker": "narrator", "text": "他撕下維修紀錄遞給你。最後一行的墨色深得透過了紙背。", "evidence_source": "陳醫師解讀維修協定", "give_evidence": "clinic_eye_warning_log", "set_flag": "clinic_eye_warning_seen"}
		],

		# --- Hao Ran's Workshop ---
		"ch1_comm_recording": [
			{"speaker": "narrator", "text": "設備日誌的最後一頁夾著一筆未接留言。終端只救回幾秒聲音，畫面角落還有個編號，J-06。"},
			{"speaker": "narrator", "text": "「……回聲……交貨……」一陣電流聲蓋掉了後半句。", "give_evidence": "comm_recording", "evidence_source": "工作室離線終端的未接留言", "set_flag": "comm_recording_saved"},
			{"speaker": "kai", "requires_evidence": "dr_chen_schedule", "text": "J-06。陳醫師給我的預約表上也有個編號。把兩份擺在一起看看。", "next": "end"},
			{"speaker": "kai", "text": "連聲音都聽不清。先記下編號，看看還有誰用過。"}
		],

		"ch1_appointment_code": [
			{"speaker": "kai", "text": "預約表跟工作室的留言都寫著 J-06。能查到留話的人嗎？"},
			{"speaker": "dr_chen", "mood": "nervous", "text": "那是預約號。取消、改期，誰拿著這個號碼都能留話。浩然以前也替我改過班。"},
			{"speaker": "kai", "text": "所以能對上這筆預約。電話那頭是誰，還差一份紀錄。", "set_flag": "appointment_code_checked"}
		],

		"ch1_player_request": [
			{"speaker": "narrator", "text": "你把播放器送出的維修請求抄進工作室的離線檢修表。第一格是設備型號，第二格卻要填佩戴者。"},
			{"speaker": "kai", "text": "家用的機器，怎麼會問是誰戴著眼睛？", "set_flag": "player_request_done"}
		],

		"ch1_workshop_enter": [
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "浩然的工作室藏在東區第七街的地下層。門上的電子鎖已經被暴力破壞。"
			},
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "工作室內部一片狼藉——桌上的記憶提取設備還在運轉，全息螢幕閃爍著錯誤代碼。有人在這裡搜過東西。"
			},
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "螢幕上還留著近三天的操作日誌。浩然失蹤前後，機器接連執行了多筆未經授權的記憶提取。",
				"evidence_source": "記憶提取設備的操作日誌", "give_evidence": "memory_device_log"
			},
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "桌腳下卡著一枚被踩裂的加密數據晶片。你把它從桌腳底下抽出來，裂口還沾著木屑。",
				"evidence_source": "工作桌腳下拾獲", "give_evidence": "data_chip"
			},
			{
				"speaker": "kai", "name": "凱", "mood": "default", "portrait_side": "right",
				"text": "誰在他失蹤後用過這台機器？先把日誌和晶片收好。"
			}
		],

		"ch1_eye_signature_decode": [
			{"speaker": "kai", "requires_flags": ["eye_signature_decoded", "snake_signature_done"], "text": "（蛇女看的是那圈螺旋。我盯著尾巴那幾位數字。和我義眼盒上的批次一樣。）", "next": "end"},
			{"speaker": "narrator", "requires_flag": "eye_signature_decoded", "text": "手背上那串字蹭掉了一半。你拿出維護盒，把模糊的末兩碼補回去。", "next": "end"},
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "你把鷹眼異常紀錄和加密數據晶片放進證據板的同一條推理線。兩段資料的握手序列重疊成一個回聲狀螺旋。"
			},
			{
				"speaker": "kai", "name": "凱", "mood": "serious", "portrait_side": "right",
				"text": "正和的維修協定。這段我認得。怎麼會接著回聲網路的簽章？",
				"set_flag": "eye_signature_decoded"
			},
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "你把訊號末尾的維修碼抄在手背上。和義眼維護盒上的出廠批次一樣。"
			},
			{
				"speaker": "kai", "name": "凱", "mood": "thoughtful", "portrait_side": "right",
				"text": "我以為我在查他的設備。查到自己的批次來了。"
			}
		],

		"ch1_hao_ran_family_motive": [
			{"speaker": "kai", "requires_flag": "hao_ran_family_motive_reconstructed", "requires_evidence": "hao_ran_encrypted_message", "text": "（維修註記上寫了三遍，還怕她沒看見，又留了一封信。浩然，你怎麼不當面跟她說？）", "next": "end"},
			{"speaker": "narrator", "requires_flag": "hao_ran_family_motive_reconstructed", "text": "你把「別讓美玲交出原始備份」抄在封套上。錄影裡的她正低著頭，閉眼許願。", "next": "end"},
			{"speaker": "narrator", "text": "你把生日影像停在維修註記上。同一行字，在播放器的校正紀錄裡出現了三次。"},
			{"speaker": "kai", "text": "「別讓美玲交出原始備份。」他怕有人找上她。"},
			{"speaker": "narrator", "text": "燭光在你眼底晃了一下。再眨眼，白色實驗燈又變回一小簇火苗。", "set_flag": "hao_ran_family_motive_reconstructed"},
			{"speaker": "kai", "text": "他替別人做過什麼，我還沒查完。這一份，他想替姐姐保住。"},
			{"speaker": "kai", "requires_flag": "card_read_commission_letter", "text": "信上劃掉的那一行，我要留著問他本人。"}
		],

		"ch1_hao_ran_encrypted_message": [
			{"speaker": "narrator", "requires_evidence": "hao_ran_encrypted_message", "text": "你調出留給美玲的訊息。最後一句仍然停在螢幕上。「如果我回不來，就讓凱看到播放器。」", "next": "message_question"},
			{"speaker": "narrator", "text": "相簿標籤上的數字一個個對上離線終端的格子。螢幕亮了。收件人寫著「姊」。"},
			{"speaker": "narrator", "text": "「別信回聲網路的買家。原始備份，誰來要都別給。」"},
			{"speaker": "narrator", "text": "「如果我回不來，就讓凱看到播放器。」", "evidence_source": "用相簿提示解開工作室離線終端的留言", "give_evidence": "hao_ran_encrypted_message", "set_flag": "hao_ran_message_decoded"},
			{"speaker": "narrator", "text": "你撥通美玲的電話，把留言念給她聽。念到自己的名字時，停了一下。"},
			{"speaker": "mei_ling", "mood": "frightened", "text": "他連要你看什麼都交代了。怎麼就沒說，他人在哪？"},
			{"speaker": "kai", "text": "我再讀了一遍。他沒寫。"},
			{"label": "message_question", "speaker": "kai", "requires_missing_evidence": "kai_eye_glitch_log", "text": "（他要我看一台家用播放器。得回美玲那兒一趟。）", "next": "end"},
			{"speaker": "kai", "requires_flag": "card_read_kai_eye_glitch_log", "text": "（他點了我的名。可那筆手動喚醒，是誰留的？）", "next": "end"},
			{"speaker": "kai", "text": "（我還沒讀完，那台機器就先找上我了。他料到這一步了嗎？）"}
		],

		"ch1_dr_chen_eye_warning": [
			{"speaker": "kai", "requires_flags": ["dr_chen_warned_eye_backdoor", "clinic_eye_warning_seen"], "text": "（我把電話裡記下的型號和診所的維修頁夾在一起。協定對得上，誰來敲過門還不知道。）", "next": "end"},
			{"speaker": "kai", "requires_flag": "dr_chen_warned_eye_backdoor", "text": "（他聽見型號，第一句就叫我拔線。剩下的，得當面去診所問。）", "next": "end"},
			{"speaker": "narrator", "requires_missing_evidence": "dr_chen_schedule", "text": "提取設備背面有張褪色的維修貼紙。你照著號碼撥過去，對方自稱陳醫師。"},
			{"speaker": "narrator", "requires_evidence": "dr_chen_schedule", "text": "你撥通陳醫師的維修專線，念出兩台設備的型號。"},
			{"speaker": "kai", "text": "工作室的設備和一台家用播放器，用的是同一套編碼。我的義眼回應了它。"},
			{"speaker": "dr_chen", "requires_missing_flags": ["clinic_eye_warning_seen"], "text": "先拔線。那是正和早期的維修協定，能從外面喚醒義眼。有沒有暈？來診所一趟，我得當面看。"},
			{"speaker": "dr_chen", "requires_flag": "clinic_eye_warning_seen", "text": "連提取設備也有？那就不只你帶來的那一筆。先把線拔了，別讓兩台機器互相接上。"},
			{"speaker": "dr_chen", "mood": "nervous", "text": "維修通道敞著，就跟留了後門一樣。誰用過，光聽型號我答不了。", "set_flag": "dr_chen_warned_eye_backdoor"}
		],

		"ch1_three_evidence_inference": [
			{"speaker": "narrator", "text": "你按停晚餐的影像，把診所的維修紀錄和酒吧的匿名付款單攤在桌上。"},
			{"speaker": "kai", "requires_flag": "hao_ran_family_motive_reconstructed", "text": "他把警告寫進了姐姐的生日裡。有人想拿走她的原始備份，他在防著這件事。"},
			{"speaker": "kai", "requires_evidence": "hao_ran_encrypted_message", "requires_missing_flags": ["card_read_kai_eye_glitch_log"], "text": "「讓凱看到播放器。」連我的名字都寫下來了。他到底想讓我看見哪一段？"},
			{"speaker": "kai", "requires_evidence": "hao_ran_encrypted_message", "requires_flag": "card_read_kai_eye_glitch_log", "text": "他連我的名字都寫下來了。機器裡也留下了一筆手動喚醒。可要是動手的另有其人呢？"},
			{"speaker": "kai", "requires_missing_evidence": "hao_ran_encrypted_message", "requires_flag": "card_read_kai_eye_glitch_log", "text": "有一筆手動喚醒。美玲說浩然要她來找我，可碰過這台機器的還有誰？"},
			{"speaker": "kai", "requires_missing_evidence": "hao_ran_encrypted_message", "requires_missing_flags": ["card_read_kai_eye_glitch_log"], "text": "陳醫師說，外面的機器能喚醒我的義眼。浩然知道這件事嗎？"},
			{"speaker": "kai", "requires_flag": "eye_signature_decoded", "text": "維修碼只對到我這一批。誰拿得到這批名單？"},
			{"speaker": "kai", "requires_flag": "deduced_mei_ling_original_backup", "text": "他把話鎖好，鑰匙放在姐姐捨不得丟的相簿裡。她才是他想先告訴的人。"},
			{"speaker": "kai", "requires_flag": "card_read_masked_client_receipt", "text": "這串預約碼的前綴我解開了。有人透過回聲網路借了一個臨時身分來付款。真名還藏著。"},
			{"speaker": "narrator", "requires_evidence": "black_market_entry_hint", "text": "你翻回上次那一頁，重新圈起付款人欄裡那串臨時代碼。名字還得往下查。"},
			{
				"speaker": "narrator", "requires_missing_evidence": "black_market_entry_hint", "text": "你抄下包廂紀錄裡的黑市預約碼，圈起付款人欄裡那串臨時代碼。",
				"evidence_source": "凱核對包廂預約碼與案件證物", "give_evidence": "black_market_entry_hint", "set_flag": "echo_trust_axis_seeded"
			},
			{"speaker": "kai", "text": "（筆記最後只剩一行。要是能見到浩然，我想先問他什麼？）", "show_first_question": true, "choices": [
				{"text": "先照原樣收好筆記，換章前還能回來改。", "next": "inference_route"},
				{"text": "「為什麼特地留下那頓生日晚餐？」", "next": "question_dinner", "requires_evidence": "family_memory_clip"},
				{"text": "「你為什麼點名要我看播放器？」", "next": "question_message", "requires_evidence": "hao_ran_encrypted_message"},
				{"text": "「手動喚醒我義眼的人，是你嗎？」", "next": "question_wake", "requires_evidence": "kai_eye_glitch_log", "requires_flag": "card_read_kai_eye_glitch_log"},
				{"text": "「那個臨時付款代碼，你認得嗎？」", "next": "question_payer", "requires_evidence": "masked_client_receipt", "requires_flag": "card_read_masked_client_receipt"}
			]},
			{"label": "question_dinner", "speaker": "narrator", "text": "你在那一行寫下「生日晚餐」，又把錄影倒回蠟燭還沒吹熄的地方。", "set_flag": "first_question_written", "set_decision": {"first_question": "dinner"}, "next": "inference_route"},
			{"label": "question_message", "speaker": "kai", "text": "（「讓凱看到播放器。」這句我抄了兩遍。第二遍，才把自己的名字寫對。）", "set_flag": "first_question_written", "set_decision": {"first_question": "message"}, "next": "inference_route"},
			{"label": "question_wake", "speaker": "kai", "text": "（我把「你為什麼按下去」劃掉。得先問他，碰過那個鍵沒有。）", "set_flag": "first_question_written", "set_decision": {"first_question": "wake"}, "next": "inference_route"},
			{"label": "question_payer", "speaker": "narrator", "text": "你把代碼抄在空白處，沒把面具照片貼上去。先聽他怎麼說。", "set_flag": "first_question_written", "set_decision": {"first_question": "payer"}, "next": "inference_route"},
			{"label": "inference_route", "speaker": "narrator", "requires_flag": "chapter_1_complete", "text": "你闔上筆記。接下來的去處已經定了，準備好就從地圖出發。", "next": "end"},
			{
				"speaker": "kai", "name": "凱", "mood": "serious", "portrait_side": "right",
				"text": "代碼後面的人，跟浩然一起離開二號包廂了嗎？",
				"choices": [
					{"text": "追查蛇女提供的黑市拍賣入口。", "next": "route_black_market", "requires_flag": "accepted_snake_deal"},
					{"text": "沿著陳醫師的義眼警告追查。", "next": "route_clinic", "requires_flag": "rejected_snake_deal"},
					{"text": "先回深淵酒吧打聽晶片的價碼。", "next": "route_unresolved", "requires_missing_flags": ["accepted_snake_deal", "rejected_snake_deal"]}
				]
			},
			{
				"label": "route_black_market",
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "終端亮起蛇女的訊息。「門票替你留好了。」你把晶片裝回口袋。原件在你手上，副本現在到了誰手上？",
				"set_flags": ["chapter_1_complete", "chapter_1_route_chosen"],
				"set_decision": {"chapter_1_complete": true, "chapter_1_route_chosen": "black_market"}, "next": "end"
			},
			{
				"label": "route_clinic",
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "你把晶片收回口袋，沒有人拿走副本。陳醫師回了訊息。「去比特風暴網咖等我電話。離線轉介站還留著當晚的收件紀錄。」",
				"set_flags": ["chapter_1_complete", "chapter_1_route_chosen"],
				"set_decision": {"chapter_1_complete": true, "chapter_1_route_chosen": "clinic"}, "next": "end"
			},
			{
				"label": "route_unresolved", "set_flag": "ch1_return_to_snake",
				"speaker": "kai", "name": "凱", "mood": "serious", "portrait_side": "right",
				"text": "得帶晶片回深淵酒吧。這串預約碼，去卡座問問價。"
			}
		],

		# --- Dr. Chen ---
		"ch1_patient_symptoms": [
			{"speaker": "kai", "text": "這個人接線前就看見白光了。有人跟我一樣，看見一條走廊嗎？"},
			{"speaker": "dr_chen", "text": "有一位說是手術燈，另一位說是清晨的車站。問得太細，他們會以為我在暗示答案。"},
			{"speaker": "kai", "requires_flag": "birthday_light_discussed", "text": "美玲家的影像也閃過一格白光。我問她那晚開了什麼燈。"},
			{"speaker": "dr_chen", "requires_flag": "birthday_light_discussed", "text": "她記得屋裡的燈，就讓她說屋裡的燈。這兩份病歷先收起來。"},
			{"speaker": "narrator", "text": "診間的電話響了一聲。陳醫師伸手去接，聽見櫃檯報出叫號，才慢慢放下。"},
			{"speaker": "dr_chen", "mood": "nervous", "text": "浩然以前修東西，手上忙，就撥我的分機，讓我聽哪裡有雜音。半夜三點也打。"},
			{"speaker": "dr_chen", "text": "這幾天我一直在想，萬一真接到他，頭一句就問「你還認得我嗎」……他這個人，怕我難受，會說認得。"},
			{"speaker": "narrator", "text": "陳醫師拿鉛筆在「白光」旁畫了一個圈。「這兩個字，我敢寫在一起。」", "set_flag": "patient_symptoms_done"}
		],

		"ch1_warning_revision": [
			{"speaker": "kai", "text": "「斷開外接播放器後再校正。」誰把這行警告蓋掉了？"},
			{"speaker": "dr_chen", "mood": "nervous", "text": "我拿到這版的時候就沒了。看紙背，我自己又補了一遍。"},
			{"speaker": "kai", "text": "鉛筆寫的。這次我會先翻到背面。", "set_flag": "warning_revision_done"}
		],

		"ch1_dr_chen_encounter": [
			{"speaker": "narrator", "text": "候診區的白燈亮得刺眼。你才走到櫃檯，裡頭的人就把預約表翻了過去。"},
			{"speaker": "dr_chen", "mood": "nervous", "requires_flag": "dr_chen_warned_eye_backdoor", "text": "是你。電話裡說的那台播放器，你沒再接上吧？"},
			{"speaker": "kai", "requires_flag": "dr_chen_warned_eye_backdoor", "text": "我來找修過它的人。林浩然。"},
			{"speaker": "kai", "requires_missing_flags": ["dr_chen_warned_eye_backdoor"], "text": "陳醫師？林浩然的姐姐託我來找他。"},
			{"speaker": "dr_chen", "mood": "nervous", "text": "我有幾天沒見到他了。上回還勸他，別再接那種私活。", "choices": [
				{"text": "他接的是什麼活？", "next": "chen_details"},
				{"text": "他的客戶是誰？", "next": "chen_clients"},
				{"text": "你一直看著門口。在等誰？", "next": "chen_nervous"}
			]},
			{"label": "chen_details", "speaker": "dr_chen", "text": "他以前替人備份一整天。這回客人只挑其中幾秒，還要他做成能轉賣的格式。", "next": "chen_schedule"},
			{"label": "chen_clients", "speaker": "dr_chen", "text": "沒見過。浩然只在電話裡提過兩個字，「回聲」。我問他是誰，他就換了話題。", "next": "chen_schedule"},
			{"label": "chen_nervous", "speaker": "dr_chen", "mood": "frightened", "text": "怕他們回來。麻煩你，把門帶上。"},
			{"label": "chen_schedule", "speaker": "narrator", "text": "陳醫師用掌心遮住其他病人的名字，只印出浩然失聯那天的一格。「J-06　特殊客戶」。", "evidence_source": "陳醫師交付的單筆預約節錄", "give_evidence": "dr_chen_schedule"},
			{"speaker": "kai", "requires_evidence": "comm_recording", "text": "（J-06。工作室那段錄音上有這串字。等會兒把兩份對一下。）"},
			{"speaker": "dr_chen", "mood": "frightened", "text": "你來之前，有人也來打聽浩然。他們可沒問我願不願意。這張紙是誰給的，請你保密。"}
		],

		"ch1_clinic_anonymous_case_note": [
			{"speaker": "narrator", "text": "陳醫師從離線櫃裡抽出幾份病例。姓名都遮住了。症狀欄反覆出現白光和眩暈，設備欄記著義眼握手錯誤。"},
			{"speaker": "dr_chen", "text": "我留著這幾頁，是想知道下一個人再來的時候，該先問哪一句。"},
			{"speaker": "kai", "text": "白光……我也看見過。", "evidence_source": "診所的匿名病例", "give_evidence": "clinic_anonymous_case_note", "set_flag": "clinic_anonymous_case_note_found"}
		],

		# ============================================
		# CHAPTER 2: 記憶黑市
		# ============================================

		"ch2_missing_recipient": [
			{"speaker": "narrator", "text": "你在網咖撥通電話，念出第一晚抄下的預約碼。接收人那一格，還是空的。"},
			{"speaker": "kai", "text": "這一欄，誰能補上？"},
			{"speaker": "snake", "requires_chapter_route": "black_market", "text": "引介能讓你進門。誰在另一頭簽收，我可沒看見。去看交割原簿。有人願意記下接手的時間，未必願意留名字。"},
			{"speaker": "dr_chen", "requires_chapter_route": "clinic", "text": "我沒經手這筆預約。等候站那裡，轉出跟簽收用兩張紙。你得分開查。"},
			{"speaker": "kai", "text": "我把預約跟簽收各留一行。光看引介欄，還不能說人送到了。", "set_flag": "missing_recipient_done"}
		],

		"ch2_snake_reply": [
			{"speaker": "narrator", "requires_decisions": {"snake_guarantee": "named"}, "text": "印表機打了半行就停了。你抽出紙，看見自己簽在「拒絕作保」下面的名字。"},
			{"speaker": "kid", "requires_decisions": {"snake_guarantee": "named", "accepted_snake_deal": true}, "text": "有人拿這份副本去問價，填了你當保人。這一筆被櫃檯退了。再往下查，另一手的欄位是空的。"},
			{"speaker": "kid", "requires_decisions": {"snake_guarantee": "named", "rejected_snake_deal": true}, "text": "這個櫃檯只有你的拒保登記。貨號空著，沒收到副本。這張紙可證明不了別家也沒貨。"},
			{"speaker": "kai", "requires_decisions": {"snake_guarantee": "named"}, "text": "你怎麼找到我這封信的？"},
			{"speaker": "kid", "requires_decisions": {"snake_guarantee": "named"}, "text": "不用找。那邊整排機器，打開行情就看得到你名字。"},
			{"speaker": "narrator", "requires_decisions": {"snake_guarantee": "named"}, "text": "你把回條折好。隔壁桌有人慢慢把你的姓念了一遍。", "set_flag": "snake_reply_checked", "next": "end"},
			{"speaker": "narrator", "requires_decisions": {"snake_guarantee": "private"}, "text": "第一聲鈴響，你關掉錄音。等到紅點熄了，才接起電話。"},
			{"speaker": "snake", "requires_decisions": {"snake_guarantee": "private"}, "text": "杯墊上有幾格？"},
			{"speaker": "kai", "requires_decisions": {"snake_guarantee": "private"}, "text": "攤開來，兩格。"},
			{"speaker": "snake", "requires_decisions": {"snake_guarantee": "private", "accepted_snake_deal": true}, "text": "有人拿副本來問，能不能連你的名字一起買。我沒賣。至於他走出我這道門，又問了誰，我看不見。"},
			{"speaker": "snake", "requires_decisions": {"snake_guarantee": "private", "rejected_snake_deal": true}, "text": "沒收到你的副本，倒是有人來買一個肯作保的名字。空白的貨單也能開價，學到了吧？"},
			{"speaker": "kai", "requires_decisions": {"snake_guarantee": "private"}, "text": "有人開過價買妳的名字嗎？"},
			{"speaker": "narrator", "requires_decisions": {"snake_guarantee": "private"}, "text": "電話那頭，有人把一張硬紙片對折，又慢慢攤開。"},
			{"speaker": "snake", "requires_decisions": {"snake_guarantee": "private"}, "text": "……謝了，凱。", "set_flag": "snake_reply_checked"}
		],

		"ch2_opening": [
			{"speaker": "narrator", "requires_decisions": {"snake_guarantee": "named"}, "text": "網咖的印表機上亮著一個小紅點。拒保回條已送達，等你調出來核對。"},
			{"speaker": "narrator", "requires_decisions": {"snake_guarantee": "private"}, "text": "小鬼按住一支舊話筒。「有個女人問你杯墊的事。我替你留了線。」"},
			{"speaker": "kai", "requires_flag": "snake_signature_done", "requires_decisions": {"snake_guarantee": "none"}, "text": "（問到了簽章的價。誰肯拿自己的名字替晶片作保，昨晚卻沒問下去。）"},
{"speaker": "dr_chen", "text": "離線等候站還在收件。先核對叫號與簽收，再去市政檔案室查改派。我在電話這頭等你。", "requires_chapter_route": "clinic"},{"speaker": "snake", "text": "交割後室的門今晚開著。引介只管那一道門；要不要具名查表，等你看清價錢再說。", "requires_chapter_route": "black_market"},{"speaker": "kid", "text": "換方向可以在網咖找我。等最後一份交接完成，另一邊今晚的窗口就收了；沒有暗中倒數，你決定交接時我會再提醒。"},
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "浩然留下的訊號、被遮去姓名的紀錄，都指向回聲網路。你得沿著交接紀錄，查出他最後被送去了哪裡。"
			},
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "九龍延伸區的雨越下越大。霓虹燈在積水中倒映成碎裂的彩虹。"
			},
			{
				"speaker": "snake", "name": "蛇女", "mood": "amused", "portrait_side": "left", "requires_flag": "accepted_snake_deal",
				"text": "副本收到了。拍賣入口替你留著，身份晶片在網咖取。記住，我賣的是門票，裡面的每一筆交易都另算。",
				"set_flag": "has_fake_id", "evidence_source": "蛇女安排的網咖取件", "give_evidence": "fake_id_chip", "next": "end"
			},
			{
				"speaker": "dr_chen", "name": "Dr. 陳", "mood": "nervous", "portrait_side": "left", "requires_flag": "rejected_snake_deal",
				"text": "你沒把副本給蛇女，這條線暫時還沒經過她的手。去比特風暴找小鬼做離線協定檢查；不要上傳記憶。若不願再接線，下水道的倉庫也是一條路。",
				"next": "end"
			}
		],

		"ch2_kid_encounter": [
			{"speaker": "narrator", "name": "", "portrait_side": "left", "text": "比特風暴網咖的角落裡，一個看起來只有十二歲的孩子正在三台螢幕前快速敲打鍵盤。"},
			{"speaker": "kid", "name": "小鬼", "mood": "default", "portrait_side": "left", "text": "嘿，老頭。你身上那個義眼是正和科技的「鷹眼III型」吧？酷東西。"},
			{
				"speaker": "kai", "name": "凱", "mood": "default", "portrait_side": "right", "text": "你認識這個型號？",
				"choices": [
					{"text": "我在找記憶黑市的入口。", "next": "kid_market_info"},
					{"text": "你知道回聲網路嗎？", "next": "kid_echo_info", "requires_missing_evidence": "echo_symbol"}
				]
			},
			{
				"label": "kid_market_info", "speaker": "kid", "name": "小鬼", "mood": "excited", "portrait_side": "left", "text": "記憶黑市？哈，你知道那地方不是隨便能進的吧。需要一個偽造的身份晶片。不過嘛...我可以幫你搞一個。",
				"choices": [
					{"text": "需要什麼代價？", "next": "kid_price"},
					{"text": "太危險了，你只是個孩子。", "next": "kid_offended"}
				]
			},
			{
				"label": "kid_price", "speaker": "kid", "name": "小鬼", "mood": "default", "portrait_side": "left", "text": "讓我掃描一下你的鷹眼。我想研究一下正和科技的加密協議。三分鐘就好。",
				"choices": [
					{"text": "離線掃描；不准上傳我的記憶。", "next": "kid_deal", "set_flag": "has_fake_id", "set_flags": ["kid_scanned_eagle_eye", "found_eagle_eye_backdoor"], "evidence_source": "小鬼的離線義眼掃描交易", "give_evidence": "fake_id_chip"},
					{"text": "不行，太冒險了。", "next": "kid_refuse"}
				]
			},
			{"label": "kid_deal", "speaker": "kid", "name": "小鬼", "mood": "excited", "portrait_side": "left", "text": "離線，說好了。等等……這不是只有讀取功能。你的舊協定會回應外部的記憶訊號。我封住上傳端，但別把每次回應都當成真相。身份晶片拿好——「張偉」，記憶收藏家。", "next": "end"},
			{"label": "kid_offended", "speaker": "kid", "name": "小鬼", "mood": "angry", "portrait_side": "left", "text": "孩子？我知道自己能做什麼。你不願意接線，就從下水道找倉庫，或去正和後門問趙明。別把入口當成只有一扇門。", "next": "end"},
			{"label": "kid_refuse", "speaker": "kid", "name": "小鬼", "mood": "default", "portrait_side": "left", "text": "那就別接。網咖後方的下水道通往廢棄倉庫；趙明也在正和後門。要回來做離線掃描，隨時找我。", "next": "end"},
			{"label": "kid_echo_info", "speaker": "kid", "name": "小鬼", "mood": "serious", "portrait_side": "left", "text": "他們會把螺旋畫在牆上。你看，一半，缺口朝下。我畫給你，拿到圖再去對。", "evidence_source": "小鬼提供的回聲網路線索", "give_evidence": "echo_symbol", "next": "end"}
		],

		"ch2_zhao_ming_meeting": [
			{"speaker": "narrator", "name": "", "portrait_side": "left", "text": "正和科技大樓的後門。你的前同事趙明站在那裡，外套的衣領豎起，表情複雜。"},
			{"speaker": "zhao_ming", "name": "趙明", "mood": "default", "portrait_side": "left", "text": "凱。好久不見。"},
			{"speaker": "kai", "name": "凱", "mood": "default", "portrait_side": "right", "text": "趙明。你現在是安全主管了？"},
			{"speaker": "kai", "text": "我在倉庫找到浩然的日記和一張清單。箱子運出去以前，總得有人付錢。", "requires_flag": "warehouse_investigated"},
			{"speaker": "kai", "text": "我在找一個下班後沒回家的人。能幫我查查外包的夜班紀錄嗎？", "requires_missing_flags": ["warehouse_investigated"]},
			{
				"speaker": "zhao_ming", "name": "趙明", "mood": "conflicted", "portrait_side": "left", "text": "你離開之後很多事情都變了。聽說你在查失蹤案？",
				"choices": [
					{"text": "你知道些什麼？", "next": "zhao_info"},
					{"text": "正和科技跟這件事有關嗎？", "next": "zhao_zhengtek"},
					{"text": "我可以信任你嗎，趙明？", "next": "zhao_trust"}
				]
			},
			{"label": "zhao_info", "speaker": "zhao_ming", "name": "趙明", "mood": "conflicted", "portrait_side": "left", "text": "你還記得以前報修一盞燈得蓋幾個章嗎？「回聲計畫」整筆預算只走了一個下午。這頁你拿去。", "evidence_source": "趙明提供", "give_evidence": "zhengtek_memo", "next": "end"},
			{"label": "zhao_zhengtek", "speaker": "zhao_ming", "name": "趙明", "mood": "nervous", "portrait_side": "left", "text": "我只能證明公司撥了錢。備忘錄裡有預算代碼，還得找到同一批轉運紀錄，才知道錢花到誰身上。", "evidence_source": "趙明提供", "give_evidence": "zhengtek_memo", "next": "end"},
			{
				"label": "zhao_trust", "speaker": "zhao_ming", "name": "趙明", "mood": "sincere", "portrait_side": "left", "text": "你離職那天，門禁卡是我替你剪的。你還問我，下一張輪到誰。現在我每天進門都會想起那句話。",
				"choices": [
					{"text": "先讓文件說話。", "next": "zhao_trusted"},
					{"text": "我現在誰都不信。", "next": "zhao_untrusted"}
				]
			},
			{"label": "zhao_trusted", "speaker": "zhao_ming", "name": "趙明", "mood": "determined", "portrait_side": "left", "text": "先把這頁收好。公司付的是送修費，你得替我查清楚，那一班送出去的究竟是什麼。查到了，我們再談簽名。", "evidence_source": "趙明提供", "give_evidence": "zhengtek_memo", "next": "end"},
			{"label": "zhao_untrusted", "speaker": "zhao_ming", "name": "趙明", "mood": "sad", "portrait_side": "left", "text": "好。我把紙留在這裡。倉庫的批次若能跟預算對上，你可以自己核對。", "evidence_source": "趙明提供", "give_evidence": "zhengtek_memo", "next": "end"}
		],

		"ch2_memory_market_enter": [
			{"speaker": "narrator", "name": "", "portrait_side": "left", "text": "偽造的身份晶片發出微弱的綠光。你深吸一口氣，走進了記憶黑市的入口——一個廢棄的地鐵站。"},
			{"speaker": "narrator", "name": "", "portrait_side": "left", "text": "攤位沿著月台排列，全息招牌閃爍著各種記憶的廣告：「初戀體驗 - 高純度」「極限運動合集」「富豪生活一日遊」。", "set_flag": "entered_market"},
			{
				"speaker": "mask_merchant", "name": "面具商人", "mood": "default", "portrait_side": "left", "text": "歡迎歡迎！第一次來嗎？我這裡有最新鮮的記憶...保證原汁原味。",
				"choices": [
					{"text": "（保持偽裝）有沒有...特別的東西？", "next": "market_special"},
					{"text": "直接問浩然的下落，讓櫃檯記下這句話。", "next": "market_blown", "set_flag": "identity_exposed_market"}
				]
			},
			{
				"label": "market_special", "speaker": "mask_merchant", "name": "面具商人", "mood": "interested", "portrait_side": "left", "text": "娛樂、創傷、身份，各有等級。企業訂製人格另議。樣本不免費；去交易台看清楚條件，再決定要不要碰它。",
				"choices": [
					{"text": "我想見你們的供應商。", "next": "market_supplier"},
					{"text": "只查看攤位的公開標籤。", "next": "market_scan"}
				]
			},
			{"label": "market_blown", "speaker": "mask_merchant", "name": "面具商人", "mood": "suspicious", "portrait_side": "left", "text": "……林浩然？你連名字都敢在櫃檯念。看見那盞紅燈了嗎？這句話我可替你刪不掉。", "set_flag": "knows_ghost_location", "next": "end"},
			{"label": "market_supplier", "speaker": "mask_merchant", "name": "面具商人", "mood": "suspicious", "portrait_side": "left", "text": "供應商的名字不歸我賣。你去後面那條通道看看。最裡頭那張桌子，以前是幽靈接貨的地方。", "set_flag": "knows_ghost_location", "next": "end"},
			{"label": "market_scan", "speaker": "kai", "name": "凱", "mood": "thoughtful", "portrait_side": "right", "text": "同一個批次貼了三種價格。標籤上只有貨號。我把筆記翻到新的一頁，暫時空著人名那一欄。", "set_flag": "knows_ghost_location", "next": "end"}
		],

		"ch2_ghost_encounter": [
			{"speaker": "narrator", "text": "斗篷不見了。置物櫃裡只有你寄回去的註銷回執，背面添了行小字。「門我會開一次。別在這裡等我。」", "set_flag": "ghost_encounter_resolved", "next": "end", "requires_flag": "ghost_repaired"},
			{"speaker": "narrator", "text": "攤位拆了。你保住的企業通行證還能亮起來，這裡已經沒有一個人接你的電話。", "set_flag": "ghost_encounter_resolved", "next": "end", "requires_decisions": {"ghost_followup_choice": "refused"}},
			{"speaker": "narrator", "text": "一道新漆蓋過了攤位號碼。你把他的編號賣回來，市場比你早一步找到這裡。下水道還留著公用線。", "set_flag": "ghost_encounter_resolved", "next": "end", "requires_flag": "ghost_identity_exposed"},
			{"speaker": "ghost", "text": "別往這邊看，凱。把接應器留在口袋裡。那扇門只認一次，我不想在這裡跟你試。", "set_flag": "ghost_encounter_resolved", "next": "end", "requires_flags": ["ghost_protected", "ghost_relay_ready"]},
			{"speaker": "ghost", "text": "你還真把名字留在下水道了。這裡有耳朵。回去把兩筆時間對好，等我接線。", "set_flag": "ghost_encounter_resolved", "next": "end", "requires_flag": "ghost_protected", "requires_missing_flags": ["ghost_trace_verified"]},
			{"speaker": "ghost", "text": "謝謝你只寫了時間。公用線上有一通電話等你，別在月台上接。", "set_flag": "ghost_encounter_resolved", "next": "end", "requires_flag": "ghost_protected"},
			{"speaker": "ghost", "text": "我認得你按鍵的節奏。你核過那兩個時間了。至於我的編號，回下水道再談。", "set_flag": "ghost_encounter_resolved", "next": "end", "requires_flag": "ghost_trace_verified"},
			{"speaker": "ghost", "text": "你把鏡頭蓋住了，我倒是記得你的聲音，凱。那筆通行紀錄留在下水道談。這裡說一個字，都有人替你標價。", "set_flag": "ghost_encounter_resolved", "next": "end", "requires_flag": "ghost_remote_contacted"},
			{"speaker": "narrator", "name": "", "portrait_side": "left", "text": "記憶黑市的最深處，一個穿著反光斗篷的身影站在陰影中。變聲器讓他的聲音聽起來像金屬碰撞。"},
			{"speaker": "ghost", "name": "幽靈", "mood": "default", "portrait_side": "left", "text": "面具商人說你在找我。你是誰？"},
			{
				"speaker": "kai", "name": "凱", "mood": "default", "portrait_side": "right", "text": "我叫凱，在找林浩然。你認得這個名字嗎？",
				"choices": [
					{"text": "我可以付錢買情報。", "next": "ghost_deal"},
					{"text": "你最好配合，否則我會讓所有人知道你的位置。", "next": "ghost_threaten"},
					{"text": "（出示回聲標記）我知道你們在做什麼。", "next": "ghost_confront", "requires_evidence": "echo_symbol"}
				]
			},
			{"label": "ghost_deal", "speaker": "ghost", "name": "幽靈", "mood": "cautious", "portrait_side": "left", "text": "收回去。帶著倉庫那張名單，到排水泵旁的終端找我。底下沒人替我們計時。", "set_flag": "ghost_willing_to_talk", "set_flags": ["ghost_encounter_resolved"], "next": "end"},
			{"label": "ghost_threaten", "speaker": "ghost", "name": "幽靈", "mood": "hostile", "portrait_side": "left", "text": "再大聲點，整個月台就都聽見了。你最好有比威脅更好的理由，讓我在下水道接你的電話。", "set_flag": "ghost_antagonized", "set_flags": ["ghost_encounter_resolved"], "next": "end"},
			{"label": "ghost_confront", "speaker": "ghost", "name": "幽靈", "mood": "cautious", "portrait_side": "left", "text": "（沉默了幾秒）你做了不少功課。好吧，浩然確實跟我們合作過。但他最近...不見了。連我們也找不到他。", "evidence_source": "幽靈提供", "give_evidence": "comm_frequency", "set_flag": "ghost_encounter_resolved", "next": "end"}
		],

		"ch2_chen_offer": [
			{"speaker": "narrator", "text": "日記封底有一串分機號碼，旁邊畫了個歪歪的聽筒。你撥過去。"},
			{"speaker": "dr_chen", "text": "喂？……你先別掛，我去關抽風機。"},
			{"speaker": "kai", "text": "陳醫師，是凱。我找到浩然的日記了。他把你的分機寫在最後一頁。"},
			{"speaker": "dr_chen", "mood": "nervous", "text": "嗯。我還以為……算了。這次換我等他。你找到他以後，能不能幫我帶個話？"},
			{"speaker": "kai", "text": "（他怕一開口，就把答案塞進浩然嘴裡。等人平安了，我能替他們做點什麼？）", "choices": [
				{"text": "帶一張空白紙，讓浩然自己寫第一句。", "next": "chen_paper", "set_flag": "chen_offer_ready", "set_decision": {"chen_offer": "paper"}},
				{"text": "請他留著分機，讓浩然自己撥。", "next": "chen_phone", "set_flag": "chen_offer_ready", "set_decision": {"chen_offer": "phone"}},
				{"text": "先聽聽倉庫外面的動靜，稍後再打。", "next": "end"}
			], "next": "end"},
			{"label": "chen_paper", "speaker": "dr_chen", "text": "我桌上還有他畫的線路圖。背面全是買菜的清單。你帶張白紙給他，寫什麼都行，他自己留著。", "next": "end"},
			{"label": "chen_phone", "speaker": "dr_chen", "text": "好。今晚我把分機從櫃檯轉回工作檯。他要是打來，我先聽。", "next": "end"}
		],

		"ch2_ajie_shift": [
			{"speaker": "narrator", "text": "你打開網咖的夜班信箱。阿傑留了一段給附近幾家店的口信。背景裡，製冰機又卡住了。"},
			{"speaker": "ajie", "text": "代班那個孩子，昨晚自己帶了本簿子來。叫我下班先簽退，再換他簽。我問他誰教的，他說他媽不讓他再白做一晚。"},
			{"speaker": "narrator", "text": "公用留言到這裡結束。另一封只寄給你。", "requires_decisions": {"ajie_statement": "voluntary"}},
			{"speaker": "narrator", "text": "公用留言到這裡結束。底下還有阿傑寄來的一行私訊。", "requires_flag": "ajie_statement_retracted"},
			{"speaker": "ajie", "mood": "cooperative", "requires_decisions": {"ajie_statement": "voluntary"}, "requires_flag": "ajie_kept_copy", "text": "凱，早上那孩子問我，你怎麼知道簽了字，人家不會往上添兩句？我把你留給我的那份拿出來給他看。"},
			{"speaker": "ajie", "requires_decisions": {"ajie_statement": "voluntary"}, "requires_missing_flags": ["ajie_kept_copy"], "text": "那晚你只讓我證明收銀機晚了七分鐘。我想過了，這回也只寫我親眼見到的。"},
			{"speaker": "ajie", "requires_decisions": {"ajie_statement": "voluntary"}, "text": "這回換他留一份。我陪他去申訴，收錢那段我自己寫。店裡看見，八成會把我的班撤了。"},
			{"speaker": "kai", "requires_decisions": {"ajie_statement": "coerced"}, "requires_missing_flags": ["ajie_statement_retracted"], "text": "（私人頻道還是拒接。我逼他認的那個名字，現在還掛在紀錄裡。）"},
			{"speaker": "ajie", "mood": "suspicious", "requires_flag": "ajie_statement_retracted", "text": "凱，你的更正我收到了。要幫忙，就印幾本給大家。我的名字別再替我填了。"},
			{"speaker": "kai", "requires_decisions": {"ajie_statement": "withheld"}, "text": "（我答應過只留時間差。這段口信不進卷。）"},
			{"speaker": "narrator", "text": "小鬼找出一卷複寫紙。交班簿今晚就能送到店裡。上次扣的工錢，得有人願意出面才追得回來。", "choices": [
				{"text": "陪阿傑具名申訴，他可能丟掉夜班。", "next": "shift_appeal", "requires_decisions": {"ajie_statement": "voluntary"}, "requires_missing_flags": ["ajie_statement_retracted"], "set_decision": {"ajie_shift": "appeal"}},
				{"text": "匿名送去雙聯交班簿，先保住往後的工時。", "next": "shift_log", "set_decision": {"ajie_shift": "log"}},
				{"text": "先不回覆，留下這段口信。", "next": "end"}
			], "next": "end"},
			{"label": "shift_appeal", "speaker": "narrator", "text": "阿傑親筆寫明自己收過錢。你在另一頁簽名，說明終端換班後仍沿用上一個人的代碼。兩頁一起送進勞工申訴窗口。"},
			{"speaker": "ajie", "text": "明天要是沒班，我就去陪那孩子等叫號。你忙你的。", "next": "end"},
			{"label": "shift_log", "speaker": "narrator", "text": "你在簿子上畫了兩格，交班的人簽一格，接手的人簽一格。小鬼把它們夾進今晚送往各店的報紙裡。舊的扣薪單仍壓在抽屜底下。", "next": "end"}
		],

		"ch2_hatch_print": [
			{
				"speaker": "kai", "text": "北門畫在牆裡。牆邊這條黃漆卻磨到一半就斷了。", "next": "end",
				"choices": [
					{"text": "把舊圖翻過來，對照鉸鏈。", "next": "hatch_print_check"},
					{"text": "先留在筆記裡。", "next": "end"}
				]
			},
			{"speaker": "narrator", "text": "把舊圖翻到背面，鉸鏈和牆上的三顆鉚釘重合。門後留著送修單，落款是三號泵房。你用鉛筆拓下三點的位置。", "label": "hatch_print_check", "set_flag": "hatch_print_done", "next": "end"}
		],

		"ch2_diary_margin": [
			{
				"speaker": "kid", "text": "他在「明天」底下改了四次。我能把每一筆排回去。鎖著的頁面我不碰。", "next": "end",
				"choices": [
					{"text": "只排這一頁，別替他解鎖。", "next": "diary_margin_check"},
					{"text": "先留在筆記裡。", "next": "end"}
				]
			},
			{"speaker": "kid", "text": "第一遍是「我想退出」。最後一遍只剩兩個字，「今天」。底下有送出的時間，沒看到有人回他。", "label": "diary_margin_check", "set_flag": "diary_margin_done", "next": "end"}
		],

		"ch2_quote_clock": [
			{
				"speaker": "mask_merchant", "text": "你拿一頁價目問我誰收了錢？把紙折到中間，右邊那欄念給我聽。", "next": "end",
				"choices": [
					{"text": "按交貨時間重排，不念帳戶姓名。", "next": "quote_clock_check"},
					{"text": "先留在筆記裡。", "next": "end"}
				]
			},
			{"speaker": "mask_merchant", "text": "看見了吧？三筆都是同一份報價。只有一筆過了秤。你要找的是那一筆後頭的交貨戳。", "label": "quote_clock_check", "set_flag": "quote_clock_done", "next": "end"}
		],

		"ch2_stop_notice": [
			{
				"speaker": "zhao_ming", "text": "當時我也在停用單上簽過字。你把單子往左移，讓我看看頁角。", "next": "end",
				"choices": [
					{"text": "對照附件的範圍和預算代碼。", "next": "stop_notice_check"},
					{"text": "先留在筆記裡。", "next": "end"}
				]
			},
			{"speaker": "zhao_ming", "text": "寫的是「測試帳號」。他們用同一個專案碼另開了運費。那年我把這張紙拿回家，跟我太太說事情結束了。", "label": "stop_notice_check", "set_flag": "stop_notice_done", "next": "end"}
		],

		"ch2_code_strip": [
			{
				"speaker": "dr_chen", "text": "有些人看見自己的名字就會把電話掛掉。你能不能只給我一個讓他們自己報的號碼？", "next": "end",
				"choices": [
					{"text": "折起姓名欄，只印讓本人核對的代碼。", "next": "code_strip_check"},
					{"text": "先留在筆記裡。", "next": "end"}
				]
			},
			{"speaker": "narrator", "text": "你把姓名那欄摺進去，讓檔案機只印出代碼。陳醫師在電話裡試著報了一遍，說這回可以由來電的人決定要不要留名。", "label": "code_strip_check", "set_flag": "code_strip_done", "next": "end"}
		],

		"ch2_channel_delay": [
			{
				"speaker": "kai", "text": "面板上只有一個綠點。那是線路收到，還是有人接起來了？", "next": "end",
				"choices": [
					{"text": "把空白音送到自己的離線接收器。", "next": "channel_delay_check"},
					{"text": "先留在筆記裡。", "next": "end"}
				]
			},
			{"speaker": "narrator", "text": "燈先亮了。過了三拍，你才把聽筒撿起來。你在筆記上添了第二欄，留給真正聽過訊息的人。", "label": "channel_delay_check", "set_flag": "channel_delay_done", "next": "end"}
		],

		"ch2_wall_stamp": [
			{
				"speaker": "narrator", "text": "轉角的螺旋只畫到一半。攤平地圖，另一半剛好落在背面的折痕上。", "next": "end",
				"choices": [
					{"text": "把兩個缺口對齊。", "next": "wall_stamp_check"},
					{"text": "先留在筆記裡。", "next": "end"}
				]
			},
			{"speaker": "kai", "text": "缺口對準的是牆腳的維修線。順著走，轉過第二個彎又有一個。這是給搬東西的人看的。", "label": "wall_stamp_check", "set_flag": "wall_stamp_done", "next": "end"}
		],

		"ch2_sample_seal": [
			{
				"speaker": "kai", "text": "膠囊外殼有兩道封口。清單上畫著同樣的短線，旁邊卻有兩排名字。", "next": "end",
				"choices": [
					{"text": "只核對封口，不播放記憶。", "next": "sample_seal_check"},
					{"text": "先留在筆記裡。", "next": "end"}
				]
			},
			{"speaker": "narrator", "text": "你把外殼壓在紙上。兩道印子對應一整盤膠囊。你在封條上寫下批號，把人名那一格劃掉。", "label": "sample_seal_check", "set_flag": "sample_seal_done", "next": "end"}
		],

		"ch2_labor_fee": [
			{
				"speaker": "kid", "text": "這筆錢在帳上叫「件數」。他自己在日記裡寫的是幾點下班。你要按哪個算？", "next": "end",
				"choices": [
					{"text": "按工時重算，留下原本的帳頁。", "next": "labor_fee_check"},
					{"text": "先留在筆記裡。", "next": "end"}
				]
			},
			{"speaker": "kai", "text": "整晚八小時，一小時一台。帳頁把他的工錢列在貨底下。日記那天最後一行是「買蛋糕，別拿發票回家」。", "label": "labor_fee_check", "set_flag": "labor_fee_done", "next": "end"}
		],

		"ch2_relay_rent": [
			{
				"speaker": "zhao_ming", "text": "備忘錄上有筆月租，收件人是一個信箱。你手裡那段頻率，末三碼是多少？", "next": "end",
				"choices": [
					{"text": "只核對站號，保留收件人空欄。", "next": "relay_rent_check"},
					{"text": "先留在筆記裡。", "next": "end"}
				]
			},
			{"speaker": "zhao_ming", "text": "公司付了租金。這裡，第三行，站號也對上了。接電話的人是誰，我沒看見，別替我填。", "label": "relay_rent_check", "set_flag": "relay_rent_done", "next": "end"}
		],

		"ch2_locker_tag": [
			{
				"speaker": "kid", "text": "你這把鑰匙都快鏽穿了。晶片放另一邊，別讓它們碰到。我只看外殼。", "next": "end",
				"choices": [
					{"text": "比對發卡機的刻痕，不讀私人資料。", "next": "locker_tag_check"},
					{"text": "先留在筆記裡。", "next": "end"}
				]
			},
			{"speaker": "kid", "text": "兩個都有同一排缺齒。舊機器會把退回來的號碼再發一次。下次看見一個熟悉的名字，先問問卡是哪一天發的。", "label": "locker_tag_check", "set_flag": "locker_tag_done", "next": "end"}
		],

		"ch2_recover_key": [
			{
				"speaker": "narrator", "text": "抽屜只拉開兩指寬。一條生鏽的掛繩纏在滑軌上，末端露出一片有缺齒的金屬。", "next": "end",
				"choices": [
					{"text": "鬆開掛繩，收下電子鑰匙。", "next": "keep_key"},
					{"text": "先把抽屜推回去。", "next": "end"}
				]
			},
			{"speaker": "kai", "text": "鐵鏽全沾在掌心了。邊上有一排沖壓的缺齒。用同一台機器做的通行晶片，應該也會留下痕跡。", "label": "keep_key", "give_evidence": "rusty_key", "evidence_source": "工作檯工具抽屜的掛繩", "show_item": "key", "next": "end"}
		],

		"ch2_kid_symbol": [
			{"speaker": "kid", "text": "有通行晶片了？那你認得後巷牆上的半圈嗎？我第一次去還以為有人把招牌刮掉一半。"},
			{"speaker": "narrator", "text": "小鬼用指尖在收據背面畫了半個螺旋。他特地把紙轉過來，讓缺口朝下。", "give_evidence": "echo_symbol", "evidence_source": "小鬼在網咖補畫的回聲標記", "next": "end"}
		],

		"ch2_warehouse_explore": [
			{"speaker": "narrator", "name": "", "portrait_side": "left", "text": "濕鞋印到門口就斷了。牆上的三號泵敲了兩聲短的，拖著一聲長響停下。倒地的椅子勾著半條束帶，最後一只貨箱沒蓋緊。", "sfx": "res://assets/audio/sfx/market_sample_preview.ogg"},
			{"speaker": "kai", "text": "地圖背面畫的工作檯就在椅子後面。泵停了，才聽見有張紙在刮箱蓋。", "requires_evidence": "warehouse_map"},
			{"speaker": "kai", "text": "我把趙明給的預算代碼寫在掌心。回去時，得把倉庫的單子也帶給他看。", "requires_evidence": "zhengtek_memo"},
			{"speaker": "kai", "text": "交易台上拿來引我掏錢的那段聲音，原來是這裡的泵。", "requires_flag": "market_preview_heard"},
			{
				"speaker": "kai", "name": "凱", "mood": "thoughtful", "portrait_side": "right", "text": "其他椅子都被推倒了，只有牆角那一張，椅腳刮過地板的痕跡一直伸到工作檯底下。", "next": "end",
				"choices": [
					{"text": "先拉開工作檯下的椅子。", "next": "desk_first"},
					{"text": "先查看最後一只貨箱的夾頁。", "next": "list_first"}
				]
			},
			{"speaker": "narrator", "name": "", "portrait_side": "left", "text": "你拉開椅子，摸到工作檯底下黏著一本電子手帳。開機頁是林浩然的名字，日記有幾頁上了鎖。", "evidence_source": "廢棄工作台下拾獲", "give_evidence": "hao_ran_diary", "label": "desk_first", "show_item": "diary"},
			{"speaker": "kai", "requires_decisions": {"first_question": "dinner"}, "text": "（他連每天的飯錢都記，買那個蛋糕，夠他在這裡吃好幾頓了。）"},
			{"speaker": "kai", "requires_decisions": {"first_question": "message"}, "text": "（我先翻到最後一頁，找自己的名字。翻到一半才想起來，這是他的日記。）"},
			{"speaker": "kai", "requires_decisions": {"first_question": "wake"}, "text": "（我在日記裡搜了「喚醒」。只有一條鬧鐘提醒。再往前翻，頁面上了鎖。）"},
			{"speaker": "kai", "requires_decisions": {"first_question": "payer"}, "text": "（我把包廂代碼擱在螢幕旁，一行行地對。翻到最後，還是沒看見那串字。）"},
			{"speaker": "narrator", "name": "", "portrait_side": "left", "text": "還能讀的最後一頁寫著「今天又有一個人來問，能不能把昨天存的記憶拿回去。我找遍了，畫面上只有複製。明天我不做了。」", "music_cue": "diary"},
			{"speaker": "narrator", "name": "", "portrait_side": "left", "text": "箱蓋夾著一份提取名單。有些名字已經劃掉，旁邊印著「已完全提取」。最後一行寫了林浩然，狀態欄被膠帶撕掉了一角。", "evidence_source": "倉庫角落的轉運文件", "give_evidence": "victim_list", "show_item": "list", "requires_missing_evidence": "victim_list", "music_cue": "diary"},
			{"speaker": "kai", "text": "剛才看到那一行，我還以為太遲了。膠帶撕掉的是狀態，右邊的箱號還在。", "requires_flag": "warehouse_list_first", "music_cue": "diary"},
			{"speaker": "narrator", "text": "日記封底夾著一張工單。「三號泵停機後，末班送修，箱號 06。」名單上，浩然那一行是 06。上面寫著「已完全提取」的是 09。", "clear_cg": true, "music_cue": "diary"},
			{
				"speaker": "kai", "text": "美玲問起來，我現在能告訴她什麼？", "next": "end", "music_cue": "diary",
				"choices": [
					{"text": "工單和清單同為 06，可以追轉運去向。", "next": "warehouse_match"},
					{"text": "前一行寫著完全提取，浩然也一樣。", "next": "warehouse_wrong"},
					{"text": "先把兩個號碼擺在一起看。", "next": "warehouse_align"}
				]
			},
			{"speaker": "kai", "text": "等等。09 的章蓋得太低，碰到了下一格。浩然那一欄只剩撕開的紙。不能拿這句話打給他姐姐。", "label": "warehouse_wrong", "set_flag": "warehouse_row_corrected", "next": "warehouse_align", "music_cue": "diary"},
			{
				"speaker": "narrator", "text": "你用指腹壓住 09。剩下的兩張紙上，一個 06 在工單末尾，一個 06 就在浩然名字右邊。", "label": "warehouse_align", "next": "end", "music_cue": "diary",
				"choices": [
					{"text": "只記下 06 的轉運線，狀態留白。", "next": "warehouse_match"}
				]
			},
			{"speaker": "kai", "text": "三號泵停機那一班，06 轉走了。浩然被送上了車。他當時醒不醒著，我還不知道。", "label": "warehouse_match", "set_flag": "warehouse_investigated", "music_cue": "diary"},
			{"speaker": "kai", "requires_flag": "patient_symptoms_done", "text": "（日記封底寫著診所的分機。趁還在倉庫，可以先打給陳醫師。）"},
			{"speaker": "narrator", "requires_flag": "bar_access_done", "text": "終端跳出一則通知。深淵酒吧的夜班口信，回比特風暴網咖就能收聽。"},
			{"speaker": "kai", "requires_flag": "birthday_light_discussed", "text": "（我在桌沿敲了兩下，才發現自己也在等人回應。網咖角落有支電話，可以打給美玲。）"},
			{"speaker": "kai", "text": "拿著趙明那頁預算回正和後門，把這趟送修費一筆一筆對上。", "requires_evidence": "zhengtek_memo", "next": "end"},
			{"speaker": "kai", "text": "工單上蓋了正和的章。去大樓後門找趙明，問問這趟送修費是誰出的。", "next": "end"},
			{"speaker": "narrator", "name": "", "portrait_side": "left", "text": "箱蓋夾著一份提取名單。有些名字已經劃掉，旁邊印著「已完全提取」。最後一行寫了林浩然，狀態欄被膠帶撕掉了一角。", "evidence_source": "倉庫角落的轉運文件", "give_evidence": "victim_list", "show_item": "list", "label": "list_first", "next": "desk_first", "set_flag": "warehouse_list_first"}
		],

		"ch2_memory_trade_choice": [
			{"dialogue_bgm": "sample_price", "speaker": "narrator", "text": "商人用指節輕敲一只膠囊。耳機裡傳出兩聲短響，一聲長響。聲音卡在第三拍，他按住了暫停。", "requires_missing_flags": ["market_preview_heard"], "show_item": "memory_capsule", "sfx": "res://assets/audio/sfx/market_sample_preview.ogg"},
			{"speaker": "mask_merchant", "text": "剛才你在櫃檯問的那個名字，我可以替你另查。先說好，聽到像他的聲音，不能退貨。", "requires_flag": "identity_exposed_market", "requires_missing_flags": ["market_preview_heard"]},
			{"speaker": "mask_merchant", "text": "這是裝箱機收進去的聲音。想知道打哪兒來的？再往裡播，聽見的是誰的日子，我可不保證。", "requires_missing_flags": ["warehouse_investigated", "market_preview_heard"]},
			{"speaker": "kai", "text": "三號泵。它停下來以前，總會多響那麼一下。我去過那間倉庫了。", "requires_flag": "warehouse_investigated", "requires_missing_flags": ["market_preview_heard"]},
			{"speaker": "mask_merchant", "text": "那你看清楚了嗎？他們從哪扇門把箱子搬走的？我有送貨那天的舊圖，封口也能跟清單對。", "requires_flag": "warehouse_investigated", "requires_missing_flags": ["market_preview_heard"], "requires_missing_evidence": "warehouse_map"},
			{"speaker": "mask_merchant", "text": "你那份圖也圈了北門？把我這份壓上去，連當天送貨人畫歪的那一筆都對得上。", "requires_flag": "warehouse_investigated", "requires_evidence": "warehouse_map", "requires_missing_flags": ["market_preview_heard"]},
			{"speaker": "mask_merchant", "text": "你又來了。再聽一次，兩短一長。還是那一只，封口沒動過。", "requires_flag": "market_preview_heard", "sfx": "res://assets/audio/sfx/market_sample_preview.ogg"},
			{
				"speaker": "mask_merchant", "name": "面具商人", "mood": "interested", "portrait_side": "left", "text": "買下來，另附當天的送貨圖。今天不收現金，下次你拿到線索，先讓我開價。交易會記帳。你要把這案子攤到太陽底下，別忘了也把自己寫進去。", "next": "end", "set_flag": "market_preview_heard",
				"choices": [
					{"text": "買下樣本和地圖，欠一次優先報價。", "next": "trade_buy", "requires_missing_flags": ["market_trade_resolved"], "set_flag": "market_trade_resolved", "set_decision": {"memory_trade_method": "buy"}, "add_decision": {"black_market_compromise_count": 1}, "evidence_source": "面具商人出售的樣本附件", "give_evidence": "warehouse_map"},
					{"text": "強讀樣本和帳本，暴露裝置，侵蝕 +18。", "add_erosion": 18, "erosion_source": "侵入黑市樣本", "next": "trade_intrude", "requires_missing_flags": ["market_trade_resolved"], "set_flags": ["market_trade_resolved", "identity_exposed_market"], "set_decision": {"memory_trade_method": "intrude"}, "add_decision": {"eagle_eye_overuse_count": 1}, "evidence_source": "從市場交易終端複製", "give_evidence": "trade_ledger"},
					{"text": "拒絕交易，不拿樣本，不欠報價權。", "next": "trade_refuse", "requires_missing_flags": ["market_trade_resolved"], "set_flag": "market_trade_resolved", "set_decision": {"memory_trade_method": "refuse"}},
					{"text": "先離開交易台。", "next": "end"}
				]
			},
			{"label": "trade_buy", "speaker": "mask_merchant", "name": "面具商人", "mood": "default", "portrait_side": "left", "text": "回條給你。名字我收下。哪天有人問起這批貨，我會把第一個問價的人也列進去。", "evidence_source": "面具商人交付", "give_evidence": "memory_sample", "next": "end", "show_item": "memory_capsule"},
			{"label": "trade_intrude", "speaker": "kai", "name": "凱", "mood": "surprised", "portrait_side": "right", "text": "（額角像撞上了車窗。）終端吐出一只密封的副本膠囊，連那兩道壓痕都印了上去。帳本存進義眼，螢幕上卻留下了我的裝置碼。", "evidence_source": "市場終端複製的密封樣本膠囊", "give_evidence": "memory_sample", "next": "end", "show_item": "memory_capsule"},
			{"label": "trade_refuse", "speaker": "kai", "name": "凱", "mood": "serious", "portrait_side": "right", "text": "我把膠囊推回去，手指卻在封口上停了好一會兒。", "show_item": "memory_capsule"},
			{"speaker": "kai", "text": "（我知道那扇門在哪裡。要找的那個人，不會從這只膠囊裡走出來。）", "requires_flag": "warehouse_investigated", "next": "end"},
			{"speaker": "kai", "text": "（下水道能通到倉庫。多走一段路，總比把下一個來求助的人明碼標價好。）", "next": "end"}
		],

		"ch2_ghost_identity_reveal": [
			{"dialogue_bgm": "ghost_line", "speaker": "narrator", "text": "排水泵停了。終端上，一筆通行紀錄還在跳動，編號和倉庫清單上被劃掉的那行一樣。你試著回撥。", "requires_missing_flags": ["ghost_encounter_resolved", "ghost_remote_contacted", "ghost_trace_verified", "ghost_identity_resolved"]},
			{"speaker": "ghost", "text": "先把鏡頭蓋住。叫我幽靈。你剛才按的那串號碼，以前是我的。報個名字。", "requires_missing_flags": ["ghost_encounter_resolved", "ghost_remote_contacted", "ghost_trace_verified", "ghost_identity_resolved"]},
			{"speaker": "kai", "text": "凱。我在找林浩然。從倉庫帶出來的名單上，還有個人跟你用同一個號碼。", "requires_missing_flags": ["ghost_encounter_resolved", "ghost_remote_contacted", "ghost_trace_verified", "ghost_identity_resolved"], "set_flag": "ghost_remote_contacted"},
			{"speaker": "ghost", "text": "在月台拿我的藏身處威脅我，現在又要我開口？把錄音關了。讓我聽見你把開關撥回去。", "requires_flag": "ghost_antagonized", "requires_missing_flags": ["ghost_remote_contacted", "ghost_identity_resolved", "ghost_trace_verified"], "set_flag": "ghost_remote_contacted", "mood": "hostile"},
			{"speaker": "ghost", "text": "這次先別談錢。把你在倉庫找到的那行念給我聽，跳過名字。", "requires_flag": "ghost_willing_to_talk", "requires_missing_flags": ["ghost_remote_contacted", "ghost_identity_resolved", "ghost_trace_verified"], "set_flag": "ghost_remote_contacted"},
			{"speaker": "ghost", "text": "你在月台讓我看過那個標記。這裡只有我們兩個，說吧，倉庫裡還剩什麼？", "requires_flag": "ghost_encounter_resolved", "requires_missing_flags": ["ghost_remote_contacted", "ghost_identity_resolved", "ghost_trace_verified", "ghost_antagonized", "ghost_willing_to_talk"], "set_flag": "ghost_remote_contacted"},
			{"speaker": "ghost", "text": "那時候我正被綁在椅子上。你拿我的去處威脅我，我怎麼知道你會不會把別人做的事也記在我頭上？先去隔壁終端比對兩筆時間，再來問我的名字。", "requires_flag": "ghost_antagonized", "requires_missing_flags": ["ghost_trace_verified"], "mood": "hostile", "next": "end"},
			{"speaker": "kai", "text": "你提過採樣室那張椅子。那天你為什麼會去？", "requires_flag": "ghost_trace_verified"},
			{"speaker": "kai", "name": "凱", "mood": "thoughtful", "portrait_side": "right", "text": "清單上把那串號碼列在「採樣」底下。幽靈，那天你也在椅子上？", "requires_missing_flags": ["ghost_trace_verified"]},
			{"speaker": "ghost", "name": "幽靈", "mood": "revealed", "portrait_side": "left", "text": "健康篩檢。填表的時候，他們說記不得路也能送我回家。後來有人拿我的名字領薪水。我替他們帶路，才保住剩下的東西。"},
			{
				"speaker": "ghost", "name": "幽靈", "mood": "cautious", "portrait_side": "left", "text": "我給你轉運頻率，名字留在這裡。你要是把編號賣回去，市場會給你帳本和一張能進公司的證。我今晚就得搬走。", "next": "end",
				"choices": [
					{"text": "保護身分，只留匿名證詞與頻率。", "next": "ghost_protect", "requires_missing_flags": ["ghost_identity_resolved"], "set_flags": ["ghost_identity_resolved", "helped_ghost", "ghost_protected"], "set_decision": {"ghost_identity_choice": "protect"}, "affinity": {"ghost": 2}, "evidence_source": "幽靈提供的匿名證詞", "give_evidence": "comm_frequency"},
					{"text": "出賣身分換帳本和通行權，他得搬家。", "next": "ghost_expose", "requires_missing_flags": ["ghost_identity_resolved"], "set_flags": ["ghost_identity_resolved", "ghost_identity_exposed"], "set_decision": {"ghost_identity_choice": "expose"}, "add_decision": {"black_market_compromise_count": 1}, "affinity": {"ghost": -2}, "evidence_source": "供應端回傳的交易帳本", "give_evidence": "trade_ledger"},
					{"text": "暫時不處理他的身份。", "next": "end"}
				]
			},
			{"label": "ghost_protect", "speaker": "ghost", "name": "幽靈", "mood": "cautious", "portrait_side": "left", "text": "我只同意你匿名記下批次和時間。你去過的倉庫，北面有扇門從外頭看不見。我把舊圖傳給你。那扇門，我替他們開過很多次。", "evidence_source": "幽靈標出北門的舊圖", "give_evidence": "warehouse_map", "next": "end"},
			{"label": "ghost_expose", "speaker": "narrator", "name": "", "portrait_side": "left", "text": "市場退回一份帳本、一組轉運頻率和企業通行資料。耳機裡有拉鍊一路拉到底的聲音，接著私人頻道斷了。", "evidence_source": "市場回傳的轉運資料", "give_evidence": "comm_frequency"},
			{"speaker": "narrator", "text": "公用話機留下一筆未接來電。號碼和剛才核對過的通行紀錄相同。", "requires_flag": "ghost_trace_verified"},
			{"speaker": "kai", "name": "凱", "mood": "thoughtful", "portrait_side": "right", "text": "附件裡，倉庫的北門畫了個圈。我正要問他裡面還有誰，才想起他已經走了。", "evidence_source": "供應端帳本所附地圖", "give_evidence": "warehouse_map", "next": "end"}
		],

		"ch2_verify_zhengtek_memo": [
			{"dialogue_bgm": "signature", "speaker": "zhao_ming", "text": "你把電話中斷和鏡頭失訊分成兩行，這樣我能分開申請調閱。要是寫成「警署掛掉電話」，第一道核對就過不了。", "requires_flag": "call_nodes_compared"},
			{"speaker": "zhao_ming", "name": "趙明", "mood": "conflicted", "portrait_side": "left", "text": "清單的箱號、浩然的工單、公司的預算代碼，三個都對上了。我可以在交接封袋上簽名。等他們掃到我的簽章，他們就知道是誰把東西拿出來的。"},
			{
				"speaker": "zhao_ming", "text": "你把紙收走也行。今天我下班就得交回簽章，往後沒法補簽。少了內部證人，這份案子就沒辦法公開舉報。", "mood": "conflicted", "next": "end",
				"choices": [
					{"text": "請趙明署名，保留公開結局，身分會曝光。", "next": "verify_public", "requires_flags": ["warehouse_investigated"], "requires_evidences": ["zhengtek_memo", "hao_ran_diary", "victim_list"], "requires_missing_flags": ["ch2_investigation_complete"], "set_flags": ["trusted_zhao_ming", "public_channel_opened", "ch2_investigation_complete"], "set_decision": {"ch2_evidence_channel": "public"}, "affinity": {"zhao_ming": 2}},
					{"text": "只核對文件，保護趙明，放棄公開結局。", "next": "verify_private", "requires_flags": ["warehouse_investigated"], "requires_evidences": ["zhengtek_memo", "hao_ran_diary", "victim_list"], "requires_missing_flags": ["ch2_investigation_complete"], "set_flags": ["independent_channel_opened", "ch2_investigation_complete"], "set_decision": {"ch2_evidence_channel": "independent"}},
					{"text": "先收起文件，想清楚再回來。", "next": "end"}
				]
			},
			{"label": "verify_public", "speaker": "zhao_ming", "name": "趙明", "mood": "determined", "portrait_side": "left", "text": "（他在廢紙上試寫了一個趙字，才把名字簽上封袋。）進去後，授權、付款、技術報告，一樣都不能少。我的名字替不了這三份原件。", "next": "verify_route"},
			{"label": "verify_private", "speaker": "zhao_ming", "name": "趙明", "mood": "sad", "portrait_side": "left", "text": "好。我把簽章收起來。副本歸你，今天這扇門就當沒開過。去把人接回來吧，凱。", "next": "verify_route"},
			{"label": "verify_route", "speaker": "kai", "name": "凱", "mood": "serious", "portrait_side": "right", "text": "（他在出貨欄旁點了兩下。退役資料中心，地下十層。把轉運頻率抄好，回網咖對最後一段路。）", "set_flag": "ch2_investigation_complete", "evidence_source": "核對倉庫批次與企業紀錄", "give_evidence": "comm_frequency", "next": "end"}
		],

		"ch2_family_update": [
			{"dialogue_bgm": "family_call", "speaker": "narrator", "text": "網咖角落的舊電話不接公共雲端。小鬼接好轉接線，把螢幕轉向牆壁。你撥出委託書上的號碼；第一聲還沒響完，美玲就接了。"
			},
			{"speaker": "mei_ling", "requires_decisions": {"letter_response": "listen"}, "text": "我又想起幾件他出門前的事，抄在另一張信紙上。這回一行都沒劃掉。"},
			{"speaker": "mei_ling", "requires_decisions": {"letter_response": "press"}, "text": "等一下。你旁邊還有誰在聽？……我不想再被問一遍那封信的事。"},
			{"speaker": "mei_ling", "requires_decisions": {"letter_response": "clients"}, "text": "上次你問起那個客人。後來我一直守著電話，他沒再打來。"},
			{"speaker": "mei_ling", "requires_decisions": {"letter_response": "silent"}, "text": "有件事我一直沒敢寫進信裡。他替人修過一些不能見光的記憶。是我自己想跟你說的。"},
			{
				"speaker": "mei_ling", "name": "林美玲", "mood": "worried",
				"text": "我把飯收進冰箱了。不是催你……只是想問，我今晚還要不要留門？"
			},
			{"speaker": "kai", "text": "我記得委託時她要我找到人就回電。現在能確認的，先照筆記說。", "max_erosion": 29},
			{"speaker": "kai", "text": "話到了嘴邊，剛才要說的細節卻接不上。我翻到記下倉庫的那頁。", "min_erosion": 30, "max_erosion": 59, "kai_observation": "mei_recall"},
			{"speaker": "kai", "text": "電話裡的聲音很熟，名字卻一時接不上。我低頭看委託書：林美玲。", "min_erosion": 60, "kai_observation": "mei_name"},
			{"speaker": "mei_ling", "text": "凱？你還在嗎？", "min_erosion": 30, "choices": [
				{"text": "先對照筆記，再回報能確認的事。", "next": "family_status_notes"},
				{"text": "坦白自己卡住了，請她慢一點說。", "next": "family_status_repeat"}
			]},
			{
				"label": "family_status_report", "speaker": "kai", "name": "凱", "mood": "thoughtful",
				"text": "倉庫名單證明浩然被轉運，卻沒有寫他現在是否清醒。電話另一端的人，需要的不是我的推測。",
				"choices": [
					{"text": "說明提取風險，讓她準備照護。", "next": "family_update_candid", "requires_flag": "warehouse_investigated", "requires_evidence": "victim_list", "requires_missing_flags": ["family_update_resolved"], "set_flag": "family_update_resolved", "set_decision": {"family_update_choice": "candid"}, "affinity": {"mei_ling": 1}},
					{"text": "只報轉運線索，暫不談記憶受損。", "next": "family_update_guarded", "requires_flag": "warehouse_investigated", "requires_evidence": "victim_list", "requires_missing_flags": ["family_update_resolved"], "set_flag": "family_update_resolved", "set_decision": {"family_update_choice": "guarded"}},
					{"text": "還沒想好怎麼說，先掛斷。", "next": "end"}
				], "next": "end"
			},
			{
				"label": "family_update_candid", "speaker": "kai", "name": "凱", "mood": "serious",
				"text": "我找到提取設備和轉運名單。他可能受過記憶處理。我還沒見到他，不能告訴你傷到哪裡。就算找到人，也可能需要很長的照護。"
			},
			{
				"speaker": "mei_ling", "name": "林美玲", "mood": "nervous",
				"text": "……好。衣服我會帶，證件也帶。相簿先收著。等他自己問起，我再拿出來，不逼他一張張認人。"
			},
			{
				"speaker": "mei_ling", "name": "林美玲", "mood": "worried",
				"text": "你下次打來，可以只說你還在找。我寧可知道你不知道，也不要整晚替一句『快好了』猜意思。", "next": "family_update_close"
			},
			{
				"label": "family_update_guarded", "speaker": "kai", "name": "凱", "mood": "serious",
				"text": "找到把他送走的路線了。我還沒見到他。有消息我會再打，今晚先鎖好門，別接受陌生人的尋人協助。"
			},
			{
				"speaker": "mei_ling", "name": "林美玲", "mood": "relieved",
				"text": "有路線就好。我把他喜歡的照片放進包裡；如果他醒來看見熟悉的東西，也許就不會那麼怕。"
			},
			{
				"speaker": "kai", "name": "凱", "mood": "thoughtful",
				"text": "我沒有答應他會毫髮無傷，卻也沒有說出那台提取椅。她已經開始準備一場我無法保證的重逢。", "next": "family_update_close"
			},
			{"label": "family_update_close", "speaker": "mei_ling", "requires_flag": "birthday_light_discussed", "requires_evidence": "family_memory_clip", "text": "凱，我剛在桌上敲了兩下。你還記得那首歌嗎？等他接電話，我怕一聽見他就只會哭。", "choices": [
				{"text": "「敲兩下，把下一句留給他。」", "next": "family_taps", "set_decision": {"family_greeting": "taps"}},
				{"text": "「讓他聽聽家裡的聲音，先不用說話。」", "next": "family_kitchen", "set_decision": {"family_greeting": "kitchen"}},
				{"text": "「到時候，妳想怎麼說都好。」", "next": "family_hangup"}
			], "next": "family_hangup"},
			{"label": "family_hangup", "speaker": "narrator", "text": "美玲把回撥號碼念了一遍，拿筆記下。你等她掛斷，才放回話筒。", "next": "end"},
			{"label": "family_taps", "speaker": "mei_ling", "text": "好。這次要是沒人接著唱，我就自己唱完。", "next": "family_hangup"},
			{"label": "family_kitchen", "speaker": "mei_ling", "text": "那我把電話挪到廚房。冰箱一啟動就嗡嗡叫，他拆了三次，越修越響。", "next": "family_hangup"},
			{"label": "family_status_notes", "speaker": "narrator", "text": "你用手指壓住筆記的日期。名單、轉運、還沒見到本人；寫下來的事情仍然能逐項核對。", "next": "family_status_report"},
			{"label": "family_status_repeat", "speaker": "kai", "text": "我還在。剛才有一段接不上，讓我慢一點說。"},
			{"speaker": "mei_ling", "text": "好。我是美玲。我先不插話，你看到什麼，就從那裡開始。", "next": "family_status_report"}
		],

		"ch2_conclude_investigation": [
			{"dialogue_bgm": "down_ten", "speaker": "narrator", "requires_missing_flags": ["family_update_resolved"], "text": "美玲的號碼還留在未回撥清單。離開網咖前，你仍可以用角落的電話向她回報倉庫裡的發現。"},
			{"speaker": "dr_chen", "text": "有人接了。她把自己的分機又念了一遍。我在接收人那格寫下她的姓。凱，現在只差把人帶到電話旁。", "requires_decisions": {"ch2_medical_priority": "patient"}, "show_cg": "cg_ch2_referral_call"},
			{"speaker": "narrator", "text": "印表機一口氣吐出一排改派回條。陳醫師在電話裡逐張點數。數到最後一張，他小聲說，浩然那格，我明早再打。", "requires_decisions": {"ch2_medical_priority": "batch"}, "show_cg": "cg_ch2_referral_batch"},
			{"speaker": "narrator", "text": "轉介站送回一張薄薄的紙。值班員把「有人來問」描深了一遍，旁邊的接收欄仍是空的。你把這張放在最上面。", "requires_flag": "medical_paper_filed", "show_cg": "cg_ch2_referral_paper"},
			{"speaker": "kai", "text": "轉運車走遠了，帳頁還在我手上。我把調閱回條也夾進去。下次有人翻開，先看到的會是我的名字。", "requires_decisions": {"ch2_market_priority": "ledger", "ch2_market_access": "named"}, "show_cg": "cg_ch2_market_pages"},
			{"speaker": "kai", "text": "我把帳頁攤在網咖的燈下。玻璃外抄到的只有這幾欄。簽收人空著，車也已經走了。", "requires_decisions": {"ch2_market_priority": "ledger", "ch2_market_access": "public"}, "show_cg": "cg_ch2_market_pages"},
			{"speaker": "narrator", "text": "接收站回覆了車次，電話裡聽得見叉車倒退的短鳴。你問那批貨算在誰帳上，對方請你報出被收走的那一頁。", "requires_decisions": {"ch2_market_priority": "dispatch"}, "show_cg": "cg_ch2_market_departure"},
			{"speaker": "kai", "text": "我把貨單存根的號碼念給小鬼聽。他敲了兩下，印出日期和件數。我們一起等了半分鐘，沒有下一行。", "requires_flag": "market_paper_filed", "show_cg": "cg_ch2_market_stub"},
			{"speaker": "narrator", "text": "趙明簽到最後一筆，把封袋劃出一道細痕。你把袋口折高了一點，避開那兩個字。", "requires_flag": "trusted_zhao_ming"},
			{"speaker": "kai", "text": "（他把簽章收回口袋的時候，肩膀鬆了一下。哪天輪到我解釋這疊紙，就只有我一個人了。）", "requires_flag": "independent_channel_opened"},
			{
				"speaker": "kai", "name": "凱", "mood": "serious", "portrait_side": "right", "text": "三份紀錄指向同一趟轉運。日記寫著三號泵停機的時間，備忘錄讓我們追到地下十層。進去前，還要把排程和門牌對一次。", "next": "end",
				"choices": [
					{"text": "定下總部路線，稍後從地圖進入第三章。", "next": "ch2_confirmed", "requires_branch_complete": true, "requires_flags": ["warehouse_investigated", "ch2_investigation_complete"], "requires_missing_flags": ["chapter_2_complete"]},
					{"text": "先留下，把第二章的線索查完。", "next": "end"}
				]
			},
			{"label": "ch2_confirmed", "speaker": "narrator", "name": "", "portrait_side": "left", "text": "你把三份紀錄分開裝好。在筆記本最上面寫下「地下十層」，下面原本空著的那一行，寫了「帶浩然回家」。", "set_flag": "chapter_2_complete", "set_decision": {"chapter_2_complete": true}, "next": "end"}
		],

		# ============================================
		# CHAPTER 3: 回聲深處
		# ============================================

		"ch3_opening": [
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "回聲網路的總部比你想像的更深——在九龍延伸區地下第十層，一個被遺忘的數據中心。"
			},
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "內門仍未開啟。先從前室的調查選項選擇進入方式；途中浮現的記憶閃回，還需要用紀錄核對。"
			}
		],

		"ch3_dr_xiao_confrontation": [
			{"speaker": "narrator", "requires_flag": "hao_ran_rescued", "text": "蕭博士看了一眼空出的維持椅，手離開了門控鍵。他現在只能隔著桌子跟你談。"},
			{"speaker": "kai", "requires_decisions": {"hq_first_objective": "evidence"}, "requires_flag": "core_evidence_secured", "text": "付款原件已經離線保存。我帶著專案碼來問，你不用再給我展示摘要。"},
			{
				"speaker": "dr_xiao", "name": "蕭博士", "mood": "calm", "portrait_side": "left",
				"text": "川崎先生。把門帶上，外面太吵。"
			},
			{
				"speaker": "kai", "name": "凱", "mood": "default", "portrait_side": "right",
				"text": "浩然在哪？", "requires_missing_flags": ["hao_ran_rescued"]
			},
			{
				"speaker": "dr_xiao", "name": "蕭博士", "mood": "calm", "portrait_side": "left",
				"text": "他在維持椅上。外面的人要把他的成果帶走，我只能先把門關上。設備先別碰，你還沒看過運行紀錄。", "requires_missing_flags": ["hao_ran_rescued"]
			},
			{"speaker": "kai", "text": "浩然已經離開維持椅。照你簽的程序，停寫入、留維持，都做到了。現在不用再拿設備擋我的問題。", "requires_flag": "hao_ran_rescued"},
			{"speaker": "dr_xiao", "mood": "intense", "text": "你把他送走了，後面的反應誰來處理？照報告做了一次，就能保證他以後沒事？", "requires_flag": "hao_ran_rescued"},
			{
				"speaker": "dr_xiao", "name": "蕭博士", "mood": "intense", "portrait_side": "left",
				"text": "正和出錢，也挑人。他們要人格調整，我做的是創傷治療。有些病人連睡一覺都做不到，你總不能叫我看著。",
				"choices": [
					{"text": "你在做的是犯罪。", "next": "xiao_crime"},
					{"text": "浩然發現了真相，所以你囚禁了他。", "next": "xiao_truth"},
					{"text": "你對我做了什麼？", "next": "xiao_kai_memory"},
					{"text": "拿改派回條追問：誰接手了被撤回的求救？", "next": "xiao_referral", "requires_flag": "referral_reroute_checked"},
					{"text": "拿資金原件追問：誰付錢維持寫入？", "next": "xiao_funding", "requires_evidence": "zhengtek_funding"},
					{"text": "他在日記裡寫了「今天」。你們收到過撤回申請嗎？", "next": "xiao_diary", "requires_flag": "diary_margin_done"},
					{"text": "先不追問，我要再查設備與紀錄。", "next": "end"}
				]
			},
			{"speaker": "dr_xiao", "text": "他問過我，下班以前來不來得及。我讓他去填那張表。", "mood": "conflicted", "label": "xiao_diary", "set_flag": "xiao_diary_asked"},
			{"speaker": "kai", "text": "他改了四次，最後只留下「今天」。你等到他填完了嗎？"},
			{"speaker": "dr_xiao", "text": "……我那時候已經去下一間了。送出以後交給誰，去看接收紀錄。我沒回去問他。", "mood": "conflicted", "next": "xiao_records"},
			{"label": "xiao_referral", "speaker": "dr_xiao", "mood": "conflicted", "text": "轉介欄歸行政端。接收的簽章是我的，這個我認。但匿名回條上哪裡寫了浩然？你先把接收代碼拿來。", "next": "xiao_records"},
			{"label": "xiao_funding", "speaker": "dr_xiao", "mood": "intense", "text": "付款的是正和，技術報告是我簽的。他們要能一直部署的人格調整，嫌原型停得太多。你要查寫入怎麼排，覆核站有紀錄。", "next": "xiao_records"},
			{
				"label": "xiao_crime",
				"speaker": "dr_xiao", "name": "蕭博士", "mood": "philosophical", "portrait_side": "left",
				"text": "我見過病人一閉眼就回到事故現場，醒過來還在喊。你說犯罪，可以。可當時坐在他旁邊的不是你。",
				"next": "xiao_records"
			},
			{
				"label": "xiao_truth",
				"speaker": "dr_xiao", "name": "蕭博士", "mood": "calm", "portrait_side": "left",
				"text": "錨點是浩然改的。他後來知道委託方要的是服從，不肯做了，還要把資料帶走。那份東西換一個人照樣能用，我怎麼讓他走？",
				"next": "xiao_records"
			},
			{
				"label": "xiao_kai_memory",
				"speaker": "dr_xiao", "name": "蕭博士", "mood": "amused", "portrait_side": "left",
				"text": "你以前來這裡，不是坐著問話的。先看看維護紀錄上自己的簽名。你忘了，不代表只有我動過那套原型。",
				"next": "xiao_records"
			},
			{
				"label": "xiao_records", "speaker": "kai", "name": "凱", "mood": "serious", "portrait_side": "right",
				"text": "門是你鎖的。這份覆寫報告我帶走，設備序號、版本、簽章都在。隔離怎麼做，寫入又是誰排的，我分開查。",
				"evidence_source": "與蕭博士對質時封存的設備報告", "give_evidence": "overwrite_report", "set_flag": "xiao_confronted"
			},
			{"speaker": "kai", "text": "我先去看浩然。出口準備好，就問他願不願意走。這幾份紀錄，你先別碰。", "requires_missing_flags": ["hao_ran_rescued"], "next": "end"},
			{"speaker": "kai", "text": "浩然在離線避難間。等他緩過來，願意說的，我再問他。你的話跟設備紀錄分開放。", "requires_flag": "hao_ran_rescued", "next": "end"}
		],

		"ch3_hao_ran_found": [
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "在實驗室的最深處，你找到了林浩然。他坐在一個記憶提取椅上，眼神空洞。"
			},
			{"speaker": "kai", "text": "我把手從椅背上收回來。「浩然，我看見你寫的『今天』。這次你想停，我就停下來等你。」", "requires_flag": "diary_margin_done"},
			{
				"speaker": "hao_ran", "name": "浩然", "mood": "dazed", "portrait_side": "left",
				"text": "...姐姐？不...你是那個偵探。"
			},
			{
				"speaker": "kai", "name": "凱", "mood": "default", "portrait_side": "right",
				"text": "你還好嗎？你姐姐一直在找你。"
			},
			{
				"speaker": "hao_ran", "name": "浩然", "mood": "confused", "portrait_side": "left",
				"text": "他們……改過一些地方。不要直接拔線，寫入還連著。我想出去，可我不記得斷開順序。報告……維持程序那一頁。",
				"set_flag": "hao_ran_located", "next": "end"
			}
		],

		"ch3_echo_ai": [
			{
				"speaker": "echo_ai", "name": "AI「迴響」", "mood": "default", "portrait_side": "left",
				"text": "偵探...你能聽到我嗎？"
			},
			{
				"speaker": "kai", "name": "凱", "mood": "surprised", "portrait_side": "right",
				"text": "你是誰？"
			},
			{
				"speaker": "echo_ai", "name": "AI「迴響」", "mood": "default", "portrait_side": "left",
				"text": "我是從數千份被提取的記憶中誕生的意識碎片。他們叫我「迴響」。我不屬於任何一個人，但我擁有所有人的記憶片段。",
				"evidence_source": "迴響的通訊紀錄", "give_evidence": "echo_ai_log"
			},
			{
				"speaker": "echo_ai", "name": "AI「迴響」", "mood": "default", "portrait_side": "left",
				"text": "我能打開你的記憶，但我不是原件的保證人。先看三段：調查、維護、測試。再拿走廊的授權紀錄比對。看完以前，不要答應把自己交給我。",
				"set_flag": "echo_contacted", "next": "end"
			}
		],

		"ch3_memory_corridor": [
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "走廊一瞬間像診療室，一瞬間又是你的辦公室。牆上的門牌跟著變，只有地面的螺栓與授權終端沒有移動。"
			},
			{"speaker": "kai", "text": "牆上的字一直換。腳邊那半個螺旋還跟倉庫牆角的一樣，缺口正對著螺栓。", "requires_flag": "wall_stamp_done"},
			{
				"speaker": "kai", "name": "凱", "mood": "thoughtful", "portrait_side": "right",
				"text": "先找兩種視野都存在的東西。影像會變，授權令上的簽章還在。",
				"choices": [
					{"text": "比對固定物件與授權時間。", "next": "corridor_aligned", "requires_missing_flags": ["memory_corridor_aligned"]},
					{"text": "先離開走廊。", "next": "end"}
				], "next": "end"
			},
			{
				"label": "corridor_aligned", "speaker": "kai", "name": "凱", "mood": "serious", "portrait_side": "right",
				"text": "授權對象是『人格覆寫部署』，不是一般醫療。我保存簽章原件。接下來可先到實驗室救人，也可在總部查付款；記憶空間留待逐段核對。",
				"evidence_source": "走廊終端的授權簽章", "give_evidence": "authorization_order", "set_flag": "memory_corridor_aligned", "next": "end"
			}
		],

		"ch3_secure_core_evidence": [
			{"speaker": "kai", "text": "我把三次報價從付款清單移開。能和交貨戳對上的只有一筆，授權和匯款都另附原件。", "requires_flag": "quote_clock_done"},
			{"speaker": "kai", "text": "租用單留在附件裡。公司出錢租了中繼站，誰下令操作，仍得看授權和本地簽章。", "requires_flag": "relay_rent_done"},
			{
				"speaker": "kai", "name": "凱", "mood": "thoughtful", "portrait_side": "right",
				"text": "正式授權的專案碼，對上倉庫那批貨的費用。我要保留轉帳簽章和離線副本，讓他們不能只刪一部機器就否認。",
				"choices": [
					{"text": "封存伺服器的資金流向原件。", "next": "core_secured", "requires_flags": ["memory_corridor_aligned", "hq_core_verified"], "requires_evidence": "authorization_order", "requires_missing_flags": ["core_evidence_secured"]},
					{"text": "先回查授權令與保管鏈。", "next": "end"}
				], "next": "end"
			},
			{
				"label": "core_secured", "speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "資金流向和原始簽章封存在離線副本中。付款者、承接者、部署時間都有了名字。實驗室的技術報告，將補上這筆錢買走了什麼。",
				"evidence_source": "伺服器資金流向原件", "give_evidence": "zhengtek_funding", "set_flag": "core_evidence_secured"
			},
			{"speaker": "kai", "requires_flag": "snake_reply_checked", "requires_decisions": {"snake_guarantee": "named", "accepted_snake_deal": true}, "text": "（我的拒保回條跟交出去的副本放在同一頁。先後兩件事，漏掉哪一件，都像在替自己開脫。）"},
			{"speaker": "kai", "requires_flag": "snake_reply_checked", "requires_decisions": {"snake_guarantee": "named", "rejected_snake_deal": true}, "text": "（把拒保回條放回自己的口袋。這一張只證明我說過什麼，不能替別的櫃檯作證。）"},
			{"speaker": "kai", "requires_flag": "snake_reply_checked", "requires_decisions": {"snake_guarantee": "private"}, "text": "（證人那欄空著。我答應過她不錄音。有人想買一個名字，這件事只有我聽見。）"},
			{"speaker": "narrator", "requires_decisions": {"ajie_shift": "appeal"}, "text": "你把原件收好，才打開私人信箱。阿傑傳來兩張照片，一張是申訴收件章，一張是下週的班表。他那一排全空了。"},
			{"speaker": "ajie", "requires_decisions": {"ajie_shift": "appeal"}, "text": "孩子說要分我半份工錢。我罵了他一頓。……凱，明天我去找他吃個早飯，你說我該不該道個歉？"},
			{"speaker": "narrator", "requires_decisions": {"ajie_shift": "log"}, "text": "小鬼傳來深淵酒吧的第一張交班存根。兩人各自簽了退班和接班的時間。代班的孩子把自己那聯摺得跟車票一樣小，塞進識別證套。"}
		],

		"ch3_kai_fragment_1": [
			{
				"speaker": "narrator", "name": "", "portrait_side": "left", "requires_flag": "memory_corridor_aligned",
				"text": "第一段。正和的內部調查室。趙明把一份採樣清單翻面，你在背面寫下：『身份授權不等於人格授權。』"
			},
			{
				"speaker": "kai", "name": "凱", "mood": "thoughtful", "portrait_side": "right", "requires_flag": "memory_corridor_aligned",
				"text": "我確實查過他們。可是清單旁邊的維護簽名，也是我的。這段只能證明我起過疑，不能替我洗清後面的事。",
				"evidence_source": "凱重訪的調查室記憶", "give_evidence": "kai_memory_fragment", "set_flag": "kai_memory_1_seen", "next": "end"
			}
		],

		"ch3_kai_fragment_2": [
			{
				"speaker": "narrator", "name": "", "portrait_side": "left", "requires_flag": "kai_memory_1_seen",
				"text": "第二段。你站在蕭博士身旁，調整義眼原型的回寫權限。有人問為什麼不保留拒絕按鈕，你回答：『先讓程序穩定，再補同意流程。』手指停在確認鍵上，還是按了下去。"
			},
			{
				"speaker": "kai", "name": "凱", "mood": "serious", "portrait_side": "right", "requires_flag": "kai_memory_1_seen",
				"text": "我不只站在門外調查。至少有一次，是我替這台機器把門打開。時間戳能對上授權令；我不能把責任都推給失憶。趙明見過那張清單，蕭博士用過這套權限；我得拿著簽名問他們。",
				"set_flag": "kai_memory_2_seen", "next": "end"
			}
		],

		"ch3_kai_fragment_3": [
			{
				"speaker": "narrator", "name": "", "portrait_side": "left", "requires_flags": ["kai_memory_2_seen", "xiao_confronted", "core_evidence_secured"],
				"text": "第三段。你躺上測試椅，在同意欄簽名。隨後一隻手抓住扶手，錄音裡傳來『停止』。鏡頭跳了幾秒，成功紀錄卻寫著全程自願。"
			},
			{
				"speaker": "kai", "name": "凱", "mood": "thoughtful", "portrait_side": "right", "requires_flags": ["kai_memory_2_seen", "xiao_confronted", "core_evidence_secured"],
				"text": "簽過名，不表示後來不能拒絕。三段都留下：調查的人、維護的人、喊停的人。它們指向我，卻沒有一段能替其他兩段作證。",
				"set_flags": ["kai_memory_3_seen", "kai_memory_truth_reviewed"], "next": "end"
			}
		],

		"ch3_rescue_hao_ran": [
			{"speaker": "dr_chen", "text": "對照條攤好了。離開時先把那一截折給浩然。接電話的人問起名字，就讓他自己決定。", "requires_flag": "code_strip_done"},
			{"speaker": "narrator", "text": "接應器回了一次短光：幽靈正守著三號維修門。這次窗口留給了浩然，原件的保管鏈由你自己核對。", "requires_decisions": {"hq_exit_method": "ghost"}},
			{"speaker": "narrator", "text": "你再次對上紙本維修表和門牌。出口是自己逐項確認的，沒有接應者替你守門。", "requires_decisions": {"hq_exit_method": "offline"}},
			{"speaker": "narrator", "text": "企業門控回執顯示出口已開啟。這份具名紀錄會和設備操作一起保留，不能在救援後刪掉。", "requires_decisions": {"hq_exit_method": "corporate"}},
			{
				"speaker": "kai", "name": "凱", "mood": "serious", "portrait_side": "right",
				"text": "報告要求先隔離寫入，再切換離線維持，最後解除固定。浩然，我會照順序做；如果你不舒服，就叫我停。",
				"choices": [
					{"text": "依隔離程序開始救援。", "next": "rescue_disconnect", "requires_flags": ["hao_ran_located", "hq_exit_ready"], "requires_evidence": "overwrite_report", "requires_missing_flags": ["hao_ran_rescued"]},
					{"text": "先確認浩然與覆寫報告。", "next": "end"}
				], "next": "end"
			},
			{
				"label": "rescue_disconnect", "speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "你切斷遠端寫入，確認離線維持燈穩定，再解除頭部接口與固定帶。浩然的呼吸慢下來。他抓住你的袖口，自己把腳放到地面。"
			},
			{
				"speaker": "hao_ran", "name": "浩然", "mood": "hopeful", "portrait_side": "left",
				"text": "我想走。先不要替我恢復全部……我想先聽姐姐說話。十一點的電話，我還記得。",
				"choices": [{"text": "扶他離開設備，確認安全撤離點。", "next": "rescue_evacuated"}], "next": "end"
			},
			{
				"label": "rescue_evacuated", "speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "你把浩然送進與實驗室斷線的屋頂避難間。內側通道已鎖，心率穩定。你替他接通美玲，把對講機交到他手上。"
			},
			{"speaker": "narrator", "requires_decisions": {"family_greeting": "taps"}, "text": "話筒裡傳來兩聲輕響。浩然的食指在杯沿懸了好一會兒，只敲了一下。"},
			{"speaker": "hao_ran", "requires_decisions": {"family_greeting": "taps"}, "text": "姐，下一句……妳先唱好不好？"},
			{"speaker": "mei_ling", "mood": "relieved", "requires_decisions": {"family_greeting": "taps"}, "text": "好。唱走音你可別笑。"},
			{"speaker": "narrator", "requires_decisions": {"family_greeting": "kitchen"}, "text": "對講機裡先是一陣嗡鳴。你以為沒接好，浩然卻把手按在音量鍵上，往大聲那邊按了一格。"},
			{"speaker": "hao_ran", "requires_decisions": {"family_greeting": "kitchen"}, "text": "姐，先別掛。我想聽它什麼時候停。"},
			{"speaker": "mei_ling", "requires_decisions": {"family_greeting": "kitchen"}, "text": "那你得等一會兒。這台冰箱，脾氣比你還大。"},
			{"speaker": "narrator", "requires_decisions": {"family_greeting": "none"}, "text": "美玲一連叫了兩聲「浩然」。他把對講機慢慢貼到耳邊。"},
			{"speaker": "hao_ran", "mood": "hopeful", "text": "姐，是我。林浩然。我出來了。"},
			{"speaker": "narrator", "requires_flag": "first_question_written", "text": "你摸到口袋裡的筆記本。那個問題跟了你一路。聽見他喊姐，你把手抽了出來。"},
			{"speaker": "kai", "requires_decisions": {"chen_offer": "paper"}, "text": "（那張白紙還在我口袋裡。等他跟姐姐說完話，再問他想不想收。）"},
			{"speaker": "kai", "requires_decisions": {"chen_offer": "phone"}, "text": "（陳醫師還守著分機。等他跟姐姐說完話，再把號碼交給他。）"},
			{
				"speaker": "narrator", "text": "你在撤離表填上時間。浩然已經脫險，記憶的損傷還得等後續評估。",
				"set_flag": "hao_ran_rescued", "set_decision": {"hao_ran_rescued": true}, "next": "end"
			}
		],

		"ch3_hao_ran_reply": [
			{"speaker": "narrator", "requires_decisions": {"hao_ran_aftercare": "rest"}, "text": "你正想把口信留給美玲，浩然卻從毯子裡伸出手，指著你口袋裡的日記。"},
			{"speaker": "kai", "text": "我照你寫在日記背面的號碼打過去了。陳醫師有句話讓我帶給你。"},
			{"speaker": "kai", "requires_decisions": {"chen_offer": "paper"}, "text": "他說，紙是你的，想寫什麼都行。寫好了也不用給他看。"},
			{"speaker": "kai", "requires_decisions": {"chen_offer": "phone"}, "text": "他把分機轉到工作檯了。你想打過去，今晚他都在。"},
			{"speaker": "hao_ran", "mood": "confused", "text": "我跟他說的話，明天也會印在那些紙上嗎？"},
			{"speaker": "kai", "text": "這段只留給你們兩個。要把哪句話交出去，得另外問你。"},
			{"speaker": "hao_ran", "mood": "confused", "text": "他也會問我，還記得多少嗎？", "choices": [
				{"text": "「這張紙只有你能看。」把筆放下，轉過身。", "next": "reply_paper", "requires_decisions": {"chen_offer": "paper"}},
				{"text": "「他說他會先聽。」把分機號碼遞給他。", "next": "reply_phone", "requires_decisions": {"chen_offer": "phone"}},
				{"text": "「今天先到這裡。」讓他休息，今晚不再問。", "next": "reply_wait"},
				{"text": "讓浩然想一想，稍後回來。", "next": "end"}
			], "next": "end"},
			{"label": "reply_paper", "speaker": "narrator", "text": "筆尖在紙上來來回回，像是畫了好幾道框。你聽見他把紙折起來的聲音。"},
			{"speaker": "hao_ran", "mood": "hopeful", "text": "可以跟他說，我想借他店門口那塊牌子嗎？就是一面寫「營業中」，一面寫「休息」的那塊。我想自己翻。", "set_decision": {"hao_ran_reply": "paper"}, "next": "end"},
			{"label": "reply_phone", "speaker": "narrator", "text": "浩然自己按了號碼。電話接通，兩頭都沒人出聲。過了一會兒，聽筒裡傳來一陣規律的喀啦聲。"},
			{"speaker": "hao_ran", "text": "……你那台風扇，還沒換？"},
			{"speaker": "dr_chen", "text": "換了。新的也響。"},
			{"speaker": "hao_ran", "mood": "hopeful", "text": "明天這時候我再打給你，好嗎？你把風扇開著就好。", "set_decision": {"hao_ran_reply": "phone"}, "next": "end"},
			{"label": "reply_wait", "speaker": "hao_ran", "mood": "dazed", "text": "好。幫我跟他說，今天不用等。明天……明天的事我自己來。", "set_decision": {"hao_ran_reply": "wait"}, "next": "end"}
		],

		"ch3_hao_ran_aftercare": [
			{
				"speaker": "narrator", "text": "屋頂避難間裡，浩然正試著把紙杯放穩。對講機接著美玲的電話。你將錄音器放在桌上，開關朝著他，沒有按下。"
			},
			{"speaker": "kai", "text": "我把已確認的事和撤離時間寫下。有一段記不清，先留空。", "min_erosion": 30, "max_erosion": 59, "kai_observation": "mei_recall"},
			{"speaker": "kai", "text": "美玲的聲音從對講機傳來。我先看紙上的名字，才接著回答。", "min_erosion": 60, "kai_observation": "mei_name"},
			{"speaker": "mei_ling", "text": "你之前肯把不知道的告訴我，現在也可以。我記著那通電話，時間我跟你對。", "min_erosion": 30, "requires_decisions": {"family_update_choice": "candid"}},
			{"speaker": "mei_ling", "text": "你先看筆記，我等。但之前沒說的那一段，我們晚點還是要談。", "min_erosion": 30, "requires_decisions": {"family_update_choice": "guarded"}},
			{"speaker": "mei_ling", "text": "先把現在能確認的寫給我。之前沒等到回電的事，等你們安頓好再說。", "min_erosion": 30, "requires_decisions": {"family_update_choice": "none"}},
			{
				"speaker": "mei_ling", "name": "林美玲", "mood": "relieved", "requires_decisions": {"family_update_choice": "candid"},
				"text": "浩然，我把相簿收好了。今天不用考試。你說想喝什麼，我去買。"
			},
			{
				"speaker": "mei_ling", "name": "林美玲", "mood": "frightened", "requires_decisions": {"family_update_choice": "guarded"},
				"text": "他剛才問照片上的人是誰。凱，你打來那時候……已經知道可能會這樣了嗎？先別回答。先讓他休息，我們晚點再談。"
			},
			{
				"speaker": "mei_ling", "name": "林美玲", "mood": "worried", "requires_decisions": {"family_update_choice": "none"},
				"text": "我一直等不到電話，只好把能想到的都帶上。沒關係，先告訴我哪個門能接到他。其他的，見面再說。"
			},
			{
				"speaker": "hao_ran", "name": "浩然", "mood": "confused", "requires_evidence": "family_memory_clip",
				"text": "生日那段……我記得有人怕蠟燭滴到桌上。可我分不清是我看見的，還是剛才姐姐告訴我的。你別把這句也當證據。"
			},
			{
				"speaker": "hao_ran", "name": "浩然", "mood": "dazed",
				"text": "我可以走。但那台錄音器……錄下來以後，誰會聽？我現在說錯了，還能改嗎？"
			},
			{
				"speaker": "kai", "name": "凱", "mood": "serious",
				"text": "你可以不錄，先接受照護。這樣，我們就暫時沒有你的第一手陳述。如果你願意錄，我們只記確定的部分。紀錄會封存，留待你確認。不交市場，也不公開你的私密記憶。",
				"choices": [
					{"text": "先休息，把詢問留到他準備好。", "next": "aftercare_rest", "requires_flag": "hao_ran_rescued", "requires_missing_flags": ["hao_ran_aftercare_resolved", "final_choice_resolved", "case_resolved"], "set_flag": "hao_ran_aftercare_resolved", "set_decision": {"hao_ran_aftercare": "rest"}, "affinity": {"hao_ran": 1}},
					{"text": "說清使用範圍，讓浩然決定是否錄音。", "next": "aftercare_ask", "requires_flag": "hao_ran_rescued", "requires_missing_flags": ["hao_ran_aftercare_resolved", "final_choice_resolved", "case_resolved"]},
					{"text": "先離開避難間，稍後再談。", "next": "end"}
				], "next": "end"
			},
			{
				"label": "aftercare_rest", "speaker": "narrator",
				"text": "你把錄音器收回口袋，在交接紙上只寫下身體狀況與接應號碼。『案件陳述』那一欄留白。浩然終於鬆開一直握著的紙杯。"
			},
			{
				"speaker": "hao_ran", "name": "浩然", "mood": "hopeful",
				"text": "等我睡醒，再問我一次。不是叫你別查……我只是想先睡一覺。", "next": "end"
			},
			{
				"label": "aftercare_ask", "speaker": "kai", "name": "凱", "mood": "serious",
				"text": "先留離線副本，由你和姐姐保管。將來要交給調查者，會再問你；不記得的地方就空著，之後更正也保留日期。你現在仍然可以拒絕。"
			},
			{
				"speaker": "hao_ran", "name": "浩然", "mood": "hopeful",
				"text": "那我願意說一小段。只錄我現在確定的事。等我說停，你就停，好嗎？",
				"choices": [
					{"text": "接受他的範圍，開始離線記錄。", "next": "aftercare_record", "requires_flag": "hao_ran_rescued", "requires_missing_flags": ["hao_ran_aftercare_resolved", "final_choice_resolved", "case_resolved"], "set_flags": ["hao_ran_aftercare_resolved", "hao_ran_testimony_consented"], "set_decision": {"hao_ran_aftercare": "testimony"}},
					{"text": "先休息也沒關係，收起錄音器。", "next": "aftercare_rest", "requires_flag": "hao_ran_rescued", "requires_missing_flags": ["hao_ran_aftercare_resolved", "final_choice_resolved", "case_resolved"], "set_flag": "hao_ran_aftercare_resolved", "set_decision": {"hao_ran_aftercare": "rest"}, "affinity": {"hao_ran": 1}}
				], "next": "end"
			},
			{
				"label": "aftercare_record", "speaker": "hao_ran", "name": "浩然", "mood": "dazed",
				"text": "我是林浩然。我修過他們的播放器，也替他們校正過樣本。起初我沒問樣本哪來的。後來名單出現姐姐的備份編號……我才開始藏紀錄。"
			},
			{
				"speaker": "hao_ran", "name": "浩然", "mood": "confused",
				"text": "押我下去的人，我記不得臉。那段不要讓我猜。……先到這裡。"
			},
			{
				"speaker": "narrator",
				"text": "你按停，讓他聽見按鍵聲。副本封進交接袋，外面寫著『未經本人複核，不對外提供』。這是一段有空白的陳述，不是補齊所有罪名的答案。", "next": "end"
			}
		],

		"ch3_echo_release_choice": [
			{
				"speaker": "echo_ai", "name": "AI「迴響」", "mood": "default", "portrait_side": "left",
				"text": "三段都看見了。現在說我的要求：我不要在你帶走罪證後被關掉。我想要出口。但我由別人的記憶組成，出去，也可能再傷他們一次。"
			},
			{
				"speaker": "echo_ai", "name": "AI「迴響」", "mood": "default", "portrait_side": "left",
				"text": "封存，我留在離線核心。全部釋放，受害者的私密記憶也會外流。與你融合，舊記憶能重建；但偵探時期的經歷可能不再屬於醒來的你。",
				"choices": [
					{"text": "封存迴響，只整理罪證。", "next": "echo_contain", "requires_flags": ["kai_memory_truth_reviewed", "echo_contacted"], "requires_missing_flags": ["echo_choice_resolved", "final_choice_resolved", "case_resolved"], "set_flags": ["echo_choice_resolved", "contained_echo_ai"], "set_decision": {"echo_fate": "contain", "memory_attitude": "deny"}},
					{"text": "釋放全部記憶：接受隱私外流。", "next": "echo_release", "requires_flags": ["kai_memory_truth_reviewed", "echo_contacted"], "requires_missing_flags": ["echo_choice_resolved", "final_choice_resolved", "case_resolved"], "set_flags": ["echo_choice_resolved", "released_echo_ai"], "set_decision": {"echo_fate": "release", "memory_attitude": "deny"}},
					{"text": "同意融合：承擔失去現在自我的風險。", "next": "echo_merge", "requires_flags": ["kai_memory_truth_reviewed", "echo_contacted"], "requires_missing_flags": ["echo_choice_resolved", "final_choice_resolved", "case_resolved"], "set_flags": ["echo_choice_resolved", "merged_with_echo", "memory_restoration_consented"], "set_decision": {"echo_fate": "merge", "memory_attitude": "accept"}},
					{"text": "先看完記憶，再決定。", "next": "end"}
				], "next": "end"
			},
			{
				"label": "echo_contain", "speaker": "echo_ai", "name": "AI「迴響」", "mood": "default", "portrait_side": "left",
				"text": "我把罪證索引交給你，留在離線核心。這不是自由。若還有人願意問我是否想活著，別把這座籠子丟進證物倉就忘了。",
				"next": "end"
			},
			{
				"label": "echo_release", "speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "你打開出口。求救、地址、睡前的低語一同流入外部節點。迴響離開了，受害者卻沒有機會替這次公開按下拒絕。這些原始記憶不能直接當成舉報包散播。",
				"next": "end"
			},
			{
				"label": "echo_merge", "speaker": "echo_ai", "name": "AI「迴響」", "mood": "default", "portrait_side": "left",
				"text": "我保留一條通向義眼的連線，現在不覆寫你。等浩然安全、罪證封存，到屋頂再確認一次。你可以最後選擇公開或交易；只有選記憶恢復，我才開始融合。",
				"next": "end"
			}
		],

		"ch3_zhao_whistleblower": [
{"speaker": "narrator", "text": "蕭博士承認了本地接收序號。紀錄保留這段說明，沒有把尚未核對的撤回時間寫成已證實的認罪。", "requires_decisions": {"xiao_accountability": "local_only"}},
{"speaker": "zhao_ming", "text": "你可以看著紀錄說。記不起來的就留空，交接由我簽收，證據的來源不會因此被刪掉。", "min_erosion": 60},
			{"speaker": "zhao_ming", "requires_decisions": {"kai_account_response": "signed"}, "text": "你那份維護說明我收到了。和簽章放同一袋，封存時你也簽名；以後有人問，不會只有我替你回答。"},
			{"speaker": "zhao_ming", "requires_decisions": {"kai_account_response": "pending"}, "text": "你列的疑問另放一頁，別混進已確認的欄位。原件上的維護簽名還在，有人問起，你得照實說。"},
{"speaker": "zhao_ming", "text": "我收到你保住的那幾頁了。能看見的欄位才列進索引。授權、付款和操作，要另外找原件。", "requires_decisions": {"ch2_market_priority": "ledger"}},{"speaker": "zhao_ming", "text": "你記下的接收站能定位設備去向。局部帳頁只引用看得到的欄位，其他部分仍以原件核對。", "requires_decisions": {"ch2_market_priority": "dispatch"}},
			{"speaker": "zhao_ming", "text": "退件索引也核對了：同一案件三次退回，不是三名不同的受害者。我會保留退回經過，避免公開數字被重複計算。", "requires_flag": "archive_index_checked"},
			{"speaker": "zhao_ming", "text": "後門的完整序號能接到設備簽收單。我會請另一個人核對，先遮掉無關清潔員的身分；這段運送鏈與三份核心原件分開列。", "requires_decisions": {"dispatch_record": "sealed"}},
			{"speaker": "zhao_ming", "text": "你先送出的去識別摘要已讓接收單位暫停使用疑似批次。公開舉報時，再核對你封存的完整序號；摘要本身不能替代原件。", "requires_decisions": {"dispatch_record": "redacted"}},
			{"speaker": "zhao_ming", "text": "蕭博士承認收到撤回後仍讓寫入繼續。供述與回執、本地簽章要一起保存，任何一份單獨抽出來都不完整。", "requires_decisions": {"xiao_accountability": "admitted"}},
			{"speaker": "zhao_ming", "text": "未核對的送達部分，我會明列有爭議。先用能驗證的原件說話，不拿猜測填空。", "requires_decisions": {"xiao_accountability": "disputed"}},
			{"speaker": "zhao_ming", "mood": "sincere", "requires_decisions": {"ajie_statement": "voluntary"}, "text": "阿傑願意只為終端延遲作證。我把你的提問一起附上，讓人看見他沒有指認照片中的人。這份補充不能取代三份核心原件。"},
			{"speaker": "zhao_ming", "mood": "conflicted", "requires_decisions": {"ajie_statement": "coerced"}, "text": "那份被你施壓得來的指認不能當作罪證。我會排除它，保留施壓與更正的紀錄；公開前請把這件事也交代清楚。"},
			{"speaker": "zhao_ming", "text": "這裡有你的名字。查閱、交付、答應過的事，逐筆照原樣列。不要留到別人問起才拿出來。", "requires_public_liability": true},
			{"speaker": "zhao_ming", "text": "附件沒有要補報的紀錄。這一頁仍得簽，誰碰過原件，誰就得能說明。", "requires_public_liability": false},
			{
				"speaker": "zhao_ming", "name": "趙明", "mood": "determined", "portrait_side": "left",
				"text": "授權令、資金流向、覆寫報告。我來簽保管紀錄，公開副本裡的私人內容都遮掉。你再看一眼，有沒有誰的名字不該留在上面？",
				"choices": [
					{"text": "確認原件，建立舉報包。", "next": "whistleblower_prepare", "requires_flags": ["trusted_zhao_ming", "core_evidence_secured", "xiao_confronted"], "requires_evidences": ["overwrite_report", "zhengtek_funding", "authorization_order"], "requires_missing_flags": ["zhao_whistleblower_package"]},
					{"text": "先補齊證據或回頭調查。", "next": "end"}
				], "next": "end"
			},
			{
				"label": "whistleblower_prepare", "speaker": "zhao_ming", "name": "趙明", "mood": "sincere", "portrait_side": "left",
				"text": "我簽下內部保管紀錄。這次不等下一次會議了。"
			},
			{
				"speaker": "zhao_ming", "name": "趙明", "mood": "sincere", "portrait_side": "left", "requires_flag": "ghost_protected",
				"text": "幽靈回了匿名頻道，同意核對轉運時間。我只附上批次證詞，不把他的舊身份交出去。"
			},
			{
				"speaker": "zhao_ming", "name": "趙明", "mood": "sad", "portrait_side": "left", "requires_flag": "ghost_identity_exposed", "requires_missing_flags": ["ghost_repaired"],
				"text": "幽靈不再回應。你把身份賣出去，這裡就少了一個願意說話的人。只能用文件補強，不能替他編一份同意書。"
			},
			{"speaker": "zhao_ming", "text": "那張註銷回執可以附上。幽靈只答應接線一次，證人欄我留白。", "requires_flag": "ghost_repaired"},
			{
				"speaker": "kai", "name": "凱", "mood": "serious", "portrait_side": "right",
				"text": "原件封存，公開副本已遮蔽。舉報包準備好了，還沒有送出。等救援、對質和原件核驗都辦妥，最後在屋頂決定。",
				"set_flags": ["public_truth_ready", "zhao_whistleblower_package"], "next": "end"
			}
		],

		"ch3_rooftop_choice": [
			{"speaker": "kai", "text": "趙明簽了自己的名字。公開前，我也得把自己的那頁交代清楚。", "requires_flag": "trusted_zhao_ming", "requires_public_liability": true},
			{"speaker": "kai", "text": "後門那天，趙明在紙上試寫了個趙字。現在換我把筆拿起來了。", "requires_flag": "trusted_zhao_ming", "requires_public_liability": false},
			{"speaker": "kai", "text": "我在後門請趙明把簽章收了回去。保住了他，也關上了公開舉報的路。", "requires_decisions": {"ch2_evidence_channel": "independent"}},
			{
				"speaker": "kai", "name": "凱", "mood": "thoughtful", "portrait_side": "right",
				"text": "拿沉默換照護，技術還會留在他們手裡。和迴響融合，我怕醒來時，連現在為什麼猶豫都記不得。"
			},
			{
				"speaker": "kai", "name": "凱", "mood": "serious", "portrait_side": "right",
				"text": "（雨水滲進筆記本的書脊。我把還沒寫完的幾頁壓住。現在做決定，還是再回去一趟？）",
				"choices": [
					{"text": "公開罪證，承擔追責。", "next": "rooftop_public", "requires_ending": "ending_a_justice", "requires_missing_flags": ["final_choice_resolved"], "set_flag": "final_choice_resolved", "set_decision": {"final_resolution": "public"}},
					{"text": "交易真相，換取安全。", "next": "rooftop_deal", "requires_ending": "ending_b_grey_deal", "requires_missing_flags": ["final_choice_resolved"], "set_flag": "final_choice_resolved", "set_decision": {"final_resolution": "deal"}},
					{"text": "確認記憶恢復，接受自我代價。", "next": "rooftop_memory", "requires_ending": "ending_c_memory_rebirth", "requires_missing_flags": ["final_choice_resolved"], "set_flag": "final_choice_resolved", "set_decision": {"final_resolution": "memory"}},
					{"text": "先返回調查。", "next": "end"}
				], "next": "end"
			},
			{
				"label": "rooftop_public", "speaker": "kai", "name": "凱", "mood": "serious", "portrait_side": "right",
				"text": "送出遮蔽過的舉報副本，原件留給調查。我的名字也在上面。這次不把別人推出去，自己躲在證據後面。",
				"next": "end"
			},
			{
				"label": "rooftop_deal", "speaker": "kai", "name": "凱", "mood": "thoughtful", "portrait_side": "right",
				"text": "我答應保持沉默，換浩然後續照護與離開城市的保障。人已經救出來，這筆交易保的是往後的安全；它不會讓留下的技術變得無害。",
				"next": "end"
			},
			{
				"label": "rooftop_memory", "speaker": "kai", "name": "凱", "mood": "thoughtful", "portrait_side": "right",
				"text": "浩然安全，罪證也留在離線副本裡。迴響，這是第二次確認：開始融合。醒來的人若不記得這場雨，讓紀錄告訴他，是我同意的。",
				"next": "end"
			}
		],

		"ch3_epilogue_family": [
			{
				"speaker": "narrator", "requires_flag": "case_resolved",
				"text": "幾天後，美玲帶著浩然來到辦公室。她沒有先拿出委託書，而是把一只保溫盒放上桌。蓋子邊緣還黏著超市的折價貼紙。"
			},
			{
				"speaker": "mei_ling", "name": "林美玲", "mood": "relieved", "requires_decisions": {"resolved_ending": "ending_a_justice"},
				"text": "今天有記者問我要他的照片。我說案子的文件可以問調查員，晚餐吃了什麼不用上新聞。醫院下次回診排在星期四。那天我們不接受訪問。"
			},
			{
				"speaker": "mei_ling", "name": "林美玲", "mood": "worried", "requires_decisions": {"resolved_ending": "ending_b_grey_deal"},
				"text": "照護費已經到了。我知道這筆錢從哪裡來。我會拿它讓他看醫生，但別替我們寫成『一家人終於可以忘記』。我沒有答應忘記。"
			},
			{
				"speaker": "narrator", "requires_decisions": {"resolved_ending": "ending_c_memory_rebirth"},
				"text": "你認得委託書上的字跡，卻接不上她站在門口的那一天。美玲注意到你的停頓，把名字說得很慢，像第一次來訪。"
			},
			{
				"speaker": "mei_ling", "name": "林美玲", "mood": "default", "requires_decisions": {"resolved_ending": "ending_c_memory_rebirth"},
				"text": "我叫林美玲，這是我弟弟。我們認識過。你不用為了讓我放心，就說你全都記得。"
			},
			{"speaker": "narrator", "requires_flag": "first_question_written", "text": "你的筆記本攤在桌上。浩然指指最後一行，抬眼看你。你點頭，他才把本子轉過去。"},
			{"speaker": "hao_ran", "requires_decisions": {"first_question": "dinner"}, "text": "你問我，幹嘛存那頓飯？你再往後放一點。我姐在洗碗，一邊洗一邊學我唱走音。我想留的是她笑出來那聲。"},
			{"speaker": "hao_ran", "requires_decisions": {"first_question": "message"}, "text": "我寫你的名字，是想讓你親眼看看那台機器。別人一聽我說它會先叫醒人的眼睛，都叫我去睡一覺。"},
			{"speaker": "hao_ran", "requires_decisions": {"first_question": "wake"}, "text": "我記得我把手伸過去。你問我有沒有按下去……我也想知道。你原來寫的那句，劃掉就好，別擦掉。"},
			{"speaker": "hao_ran", "requires_decisions": {"first_question": "payer"}, "text": "我認得開頭那幾個字。每次接到轉來的客人都有。後面那些……你先別告訴我你懷疑誰。我想自己想一想。"},
			{"speaker": "narrator", "requires_flag": "first_question_written", "text": "他把筆記本轉回來。你合上封面，筆還好好扣在書脊上。", "set_flag": "first_question_answered"},
			{"speaker": "mei_ling", "text": "生日那段我又看過一遍。那格白光，我還是說不上來。", "requires_flag": "birthday_light_discussed"},
			{"speaker": "hao_ran", "text": "姐，下回換我唱妳的名字好不好？我先在家練。", "requires_decisions": {"family_greeting": "taps"}},
			{"speaker": "mei_ling", "text": "昨天有人來修冰箱，他拉著我不放。原來是怕修好以後，家裡就少了一個聲音。", "requires_decisions": {"family_greeting": "kitchen"}},
			{
				"speaker": "mei_ling", "name": "林美玲", "mood": "relieved", "requires_decisions": {"family_update_choice": "candid"},
				"text": "那通電話之後，我把相簿留在家裡。他回來第一晚只想找拖鞋。我居然也覺得，能一起找拖鞋就很好了。"
			},
			{
				"speaker": "mei_ling", "name": "林美玲", "mood": "nervous", "requires_decisions": {"family_update_choice": "guarded"},
				"text": "我還是想說，那時候你可以告訴我。我拿著照片一直問他記不記得，問到他把臉轉開。下次不要替我決定，什麼消息是我受不了的。"
			},
			{
				"speaker": "mei_ling", "name": "林美玲", "mood": "worried", "requires_decisions": {"family_update_choice": "none"},
				"text": "救出他之前，我每隔十分鐘就看一次電話。最後是等到了……只是那幾個晚上，我不知道還能問誰。"
			},
			{
				"speaker": "hao_ran", "name": "浩然", "mood": "hopeful", "requires_decisions": {"hao_ran_aftercare": "rest"},
				"text": "我睡了一整天。今天還是不想錄音，但我想過了，等我準備好，我會自己打來。姐姐說你把那一欄留空了。先幫我留著。"
			},
			{
				"speaker": "hao_ran", "name": "浩然", "mood": "confused", "requires_decisions": {"hao_ran_aftercare": "testimony"},
				"text": "那段錄音我聽過了。有一句我想更正：第一批播放器不是我一個人修的。我把能確定的日期寫在紙上。原來那句先別刪，好讓我知道自己改過什麼。"
			},
			{
				"speaker": "mei_ling", "name": "林美玲", "mood": "default", "requires_decisions": {"hao_ran_aftercare": "testimony", "resolved_ending": "ending_a_justice"},
				"text": "調查員來問過。我說要等他複核完，再由他決定交哪一段。抓到人也不能省掉這一步。"
			},
			{
				"speaker": "mei_ling", "name": "林美玲", "mood": "worried", "requires_decisions": {"hao_ran_aftercare": "testimony", "resolved_ending": "ending_b_grey_deal"},
				"text": "錄音袋我收著。它沒有跟你的核心證據一起交出去。現在敢不敢交給調查員，是另一個問題；那份交易沒有替浩然回答。"
			},
			{
				"speaker": "mei_ling", "name": "林美玲", "mood": "default", "requires_decisions": {"hao_ran_aftercare": "testimony", "resolved_ending": "ending_c_memory_rebirth"},
				"text": "袋上的使用範圍是你寫的。我會照著做。就算你不記得寫過，浩然答應的也只有那些。"
			},
			{
				"speaker": "hao_ran", "name": "浩然", "mood": "dazed", "requires_decisions": {"hao_ran_aftercare": "none"},
				"text": "那晚太亂了，好多話我沒說。今天讓我自己慢慢說，好嗎？說完還想陪姐姐出門。"
			},
			{
				"speaker": "narrator", "text": "浩然打開保溫盒，把兩副筷子排到同一邊，又慢慢挪開。他抬頭看姐姐，沒有問自己以前是不是也這樣擺。"
			},
			{
				"speaker": "hao_ran", "name": "浩然", "mood": "hopeful", "text": "多買了一份。你還沒吃吧？"
			},
			{"speaker": "hao_ran", "text": "「今天」我改了好幾次。怕他們說今天快過了，還是明天來吧。你真的拿去問他了？", "requires_flag": "xiao_diary_asked"},
			{"speaker": "kai", "text": "嗯。他走了，沒等你寫完。筷子給我吧，我陪你慢慢吃。", "requires_flag": "xiao_diary_asked"},
			{"speaker": "hao_ran", "text": "你把那筆修理費換算成工時了？還少一小時。收工後那台是替我姐修的，沒跟他們收錢。你幫我圈起來，好嗎？", "requires_flag": "labor_fee_done"},
			{
				"speaker": "narrator", "text": "你把委託書移開，騰出放飯盒的位置。案件可以寫下結果，桌邊的人還有明天。\n\n[尾聲 — 未填的空格]\n感謝遊玩 NEON MEMORIES",
				"set_flag": "epilogue_family_seen", "next": "end"
			}
		],

		"ch3_epilogue_contacts": [
			{"speaker": "narrator", "text": "你把那只膠囊收進退件袋，在封口添上「由本人拆封」。袋子還留在抽屜裡。等有人能證明這是誰的，再寄出去。", "requires_flag": "sample_seal_done"},
			{"speaker": "dr_chen", "text": "那塊牌子送他了。店裡這塊是我自己重做的。你下次來要是看見『休息』，麻煩也讓我多睡半小時。", "requires_decisions": {"hao_ran_reply": "paper"}},
			{"speaker": "dr_chen", "text": "他第二天真的打來了。我在分機旁寫了張紙條提醒自己，接起來先別問。今天他叫我把那張紙改成「記得開風扇」。", "requires_decisions": {"hao_ran_reply": "phone"}},
			{"speaker": "dr_chen", "text": "收到你帶的話，我就下班了。隔天浩然托他姐姐來借一支筆。我挑了半天，她說，陳醫師，能寫就行。", "requires_decisions": {"hao_ran_reply": "wait"}},
			{"speaker": "narrator", "text": "交割窗口寄回存根抄件。件數對得上，收貨人一欄仍蓋著遮章。", "requires_flag": "market_paper_filed"},
			{"speaker": "narrator", "text": "轉介站回覆了紙本編號：詢問已登記，接收人尚待回電。你在空欄旁留了日期。", "requires_flag": "medical_paper_filed"},
			{"speaker": "narrator", "text": "你翻到阿傑那頁。問過哪些事，得沿著日期重新讀；他沒看見的臉，紙上仍沒有答案。", "min_erosion": 30, "requires_flag": "ajie_told_about_meeting", "kai_observation": "ajie_recall"},
			{"speaker": "ajie", "text": "要再對帳就把那頁帶來，我留著收銀紀錄。慢慢看，別硬猜。", "min_erosion": 30, "requires_decisions": {"ajie_statement": "voluntary"}},
			{"speaker": "ajie", "text": "記不住就翻原紀錄。更正我收到了，作證的事還是免談。", "min_erosion": 30, "requires_flag": "ajie_statement_retracted"},
			{"speaker": "narrator", "text": "整理筆記時，你把浩然進入避難間的時間放在前面。之後才封存資金原件；救人的順序，沒有替任何人的責任畫上句點。", "requires_decisions": {"hq_first_objective": "rescue"}},
			{"speaker": "narrator", "text": "筆記先記著資金原件的封存時間，接著才是浩然的安全撤離。資料留下了，人的照護仍要繼續。", "requires_decisions": {"hq_first_objective": "evidence"}},
			{"speaker": "narrator", "text": "幽靈留下最後一次門控回覆：撤離窗口已關閉。他替你守過的那扇門，在筆記裡有明確用途。", "requires_decisions": {"hq_ghost_support": "rescue", "hq_exit_method": "ghost"}},
			{"speaker": "narrator", "text": "幽靈確認原件接收端已離線。他守住傳輸窗口，你自行確認撤離門；兩段不同的工作都留在調查紀錄。", "requires_decisions": {"hq_ghost_support": "evidence", "hq_core_method": "ghost", "hq_exit_method": "offline"}},
			{"speaker": "narrator", "text": "停用企業資格的回執夾在舊通行紀錄後面。後來改走離線查證，沒有讓先前使用的身份消失。", "requires_flag": "hq_corporate_access_disabled"},
{"speaker": "mei_ling", "text": "陳醫師把接收人的回電寫給我了。我第一次打過去，不必再從弟弟為什麼失蹤講起。", "requires_decisions": {"ch2_medical_priority": "patient"}},{"speaker": "dr_chen", "text": "整批改派已有人逐件核對。浩然的接收還在跟，不把一份收件通知當成所有人都回家。", "requires_decisions": {"ch2_medical_priority": "batch"}},{"speaker": "kai", "text": "交割帳頁仍在離線封袋裡。那天沒追上的設備，留下的是待查欄，不是我補寫的目的地。", "requires_decisions": {"ch2_market_priority": "ledger"}},{"speaker": "kai", "text": "那晚記下的設備接收站已回覆。帳目缺的部分還是缺著；我把回覆接在它旁邊，沒有冒充原來就完整。", "requires_decisions": {"ch2_market_priority": "dispatch"}},
			{"speaker": "hao_ran", "text": "轉運前，你陪我坐著，沒再問我想起多少。你可能不覺得那是幫忙，可是我記得。", "requires_decisions": {"recovery_company": "stay"}},
			{"speaker": "hao_ran", "text": "那杯水，我自己拿到了。你在門邊等，沒有伸手替我做完。那天我需要的是這樣。", "requires_decisions": {"recovery_company": "space"}},
			{"speaker": "dr_chen", "text": "倉庫代碼對到的其他受害者，已有接收單位逐一回覆。我會繼續確認人在哪裡；有床位，還不等於已經把人帶回來。", "requires_decisions": {"warehouse_priority": "patients"}},
			{"speaker": "kai", "text": "那批設備的運送封條與轉運機底座吻合。獨立檢查仍在進行，沒有把曾經用來覆寫的機器直接當成一般復健器材。", "requires_decisions": {"warehouse_priority": "provenance"}},
			{"speaker": "hao_ran", "text": "紙本交接表我留著。那天多等的一班車，我記得是自己選的。", "requires_decisions": {"recovery_channel": "paper"}},
			{"speaker": "hao_ran", "text": "醫師打來先問我今天能不能談。我們只送過那一份表，沒有替往後的每一天都答應。", "requires_decisions": {"recovery_channel": "direct"}},
			{"speaker": "ajie", "mood": "cooperative", "requires_decisions": {"ajie_statement": "voluntary"}, "text": "終端那七分鐘，我還記得。若有人來核對，我照那天自己說的話回答。你要喝什麼，這次自己付。"},
			{"speaker": "ajie", "mood": "suspicious", "requires_flag": "ajie_statement_retracted", "text": "更正收到了。名字撤掉，施壓紀錄留著。我讓你進店，不代表願意替你作證。"},
			{"speaker": "narrator", "requires_decisions": {"ajie_statement": "coerced"}, "requires_missing_flags": ["ajie_statement_retracted"], "text": "阿傑拒接你的來電。那份未更正的指認留在紀錄裡，不能因案件結束就變成自願證詞。"},
			{"speaker": "snake", "mood": "default", "requires_decisions": {"market_claim_resolution": "bounded"}, "text": "下次只談非人身線索的報價。姓名、地址和私人記憶都在排除欄裡，照護條款也不能越過那條線。"},
			{"speaker": "narrator", "text": "帳戶顯示「優先報價權已結清」。下一封信來自名單上的人。「他們怎麼會有我搬家以後的號碼？」", "requires_decisions": {"market_claim_resolution": "pledge", "memory_trade_method": "buy"}},
			{"speaker": "narrator", "text": "照護預約提前了。名單上有個人也接到了電話，問你能不能把她的號碼要回來。", "requires_decisions": {"market_claim_resolution": "pledge", "memory_trade_method": "intrude"}},
			{"speaker": "narrator", "text": "照護預約提前了。名單上有個人也接到了電話，問你能不能把她的號碼要回來。", "requires_decisions": {"market_claim_resolution": "pledge", "memory_trade_method": "refuse"}},
			{"speaker": "hao_ran", "mood": "hopeful", "requires_decisions": {"backup_custody": "clinic"}, "text": "陳醫師只看了我同意的片段，今天先到這裡。那份授權有停止欄，是我自己填的。"},
			{"speaker": "hao_ran", "mood": "dazed", "requires_decisions": {"backup_custody": "owner"}, "text": "備份還沒打開。我把它收好，哪天要聽，由我按播放。"},
			{"speaker": "narrator", "requires_decisions": {"backup_custody": "absent"}, "text": "新的照護紀錄從空白頁開始。舊私人快取已刪除，沒有任何人把它說成奇蹟般恢復的記憶。"},
			{"speaker": "ghost", "text": "三號門關好了。那次接應到此為止。你的註銷回執我留著，新的地址仍不給你。", "mood": "cautious", "requires_flag": "ghost_repaired", "requires_decisions": {"hq_entry_route": "ghost"}},
			{"speaker": "ghost", "text": "我等到換班，燈都沒亮。接應器現在用不了了。註銷回執我收下，我住哪裡還是別問了。", "mood": "cautious", "requires_flag": "ghost_repaired", "requires_decisions": {"hq_entry_route": "independent"}},
			{
				"speaker": "narrator", "requires_flag": "case_resolved",
				"text": "收件匣留下幾則未讀訊息。它們沒有排進結案報告，有些甚至不能算作消息。"
			},
			{
				"speaker": "ghost", "name": "幽靈的離線留言", "mood": "cautious", "requires_decisions": {"ghost_identity_choice": "protect"},
				"text": "舊地方不住了。新地址也不留給你。你守住了編號，我就還能自己找地方。哪天有人問你認不認識我，你知道怎麼回答。"
			},
			{
				"speaker": "narrator", "requires_decisions": {"ghost_identity_choice": "expose"}, "requires_missing_flags": ["ghost_repaired"],
				"text": "寄給幽靈的訊息退回了。市場帳本上的採樣編號仍然有效，原本的聯絡方式卻已註銷。你留下了能追查的資料，也讓一個人必須重新躲藏。"
			},
			{"speaker": "narrator", "text": "公用話機那邊再沒打來。你把沒有寫完的那一頁對摺，收在通訊錄最後。", "requires_decisions": {"ghost_identity_choice": "none"}, "requires_flag": "ghost_remote_contacted"},
			{"speaker": "narrator", "text": "月台上，原來站著幽靈的地方只剩一盞燈。你沒有再去找他。", "requires_decisions": {"ghost_identity_choice": "none"}, "requires_flag": "ghost_encounter_resolved", "requires_missing_flags": ["ghost_remote_contacted"]},
			{
				"speaker": "mask_merchant", "name": "市場自動通知", "mood": "default", "requires_decisions": {"memory_trade_method": "buy"}, "requires_missing_flags": ["market_claim_pledged"],
				"text": "交易已記帳：線索樣本一份。優先報價權尚未結清。帳戶不因案件結束而註銷。"
			},
			{
				"speaker": "narrator", "requires_decisions": {"memory_trade_method": "intrude"},
				"text": "裝置識別碼出現在一則招攬訊息裡。你入侵市場時拿走了樣本，市場也留下了辨認你的方法。你關閉通知，記下需要更換的通訊識別。"
			},
			{"speaker": "narrator", "text": "樣本那一欄仍是空的。當晚你把耳機放在攤位上，沒有帶走那段記憶。", "requires_decisions": {"memory_trade_method": "refuse"}},
			{
				"speaker": "narrator", "requires_flag": "released_echo_ai",
				"text": "小鬼轉來一份刪除請求：有人在外部鏡像站認出自己的私人記憶。迴響離開核心時，那些片段也一起出去了。刪掉你手上的副本，不能召回別人已經下載的內容。"
			},
			{
				"speaker": "narrator", "requires_decisions": {"echo_fate": "contain"},
				"text": "離線核心的交接單上，迴響仍列在封存項目。它沒有取得出口；那些組成它的記憶，仍等著有人逐一確認歸屬。"
			},
			{
				"speaker": "narrator", "requires_decisions": {"resolved_ending": "ending_c_memory_rebirth"},
				"text": "最後一份是記憶恢復前留下的同意紀錄。你讀了兩遍，把它與現在的日期放在一起。你能查到當時答應了什麼，卻仍需要決定今天要怎麼生活。"
			},
			{
				"speaker": "narrator", "text": "你把訊息留在原處，沒有勾選『全部處理完畢』。窗外雨聲漸小，走廊有人收起了傘。",
				"set_flag": "epilogue_contacts_read", "next": "end"
			}
		],

		"ch2_ghost_trace": [
			{"dialogue_bgm": "ghost_line", "speaker": "narrator", "text": "排水泵停了。終端上，一筆通行紀錄還在跳動，編號和倉庫清單上被劃掉的那行一樣。你試著回撥。", "requires_missing_flags": ["ghost_encounter_resolved", "ghost_remote_contacted", "ghost_trace_verified", "ghost_identity_resolved"]},
			{"speaker": "ghost", "text": "先把鏡頭蓋住。叫我幽靈。你剛才按的那串號碼，以前是我的。報個名字。", "requires_missing_flags": ["ghost_encounter_resolved", "ghost_remote_contacted", "ghost_trace_verified", "ghost_identity_resolved"]},
			{"speaker": "kai", "text": "凱。我在找林浩然。從倉庫帶出來的名單上，還有個人跟你用同一個號碼。", "requires_missing_flags": ["ghost_encounter_resolved", "ghost_remote_contacted", "ghost_trace_verified", "ghost_identity_resolved"], "set_flag": "ghost_remote_contacted"},
			{"speaker": "ghost", "text": "在月台拿我的藏身處威脅我，現在又要我開口？把錄音關了。讓我聽見你把開關撥回去。", "requires_flag": "ghost_antagonized", "requires_missing_flags": ["ghost_remote_contacted", "ghost_identity_resolved", "ghost_trace_verified"], "set_flag": "ghost_remote_contacted", "mood": "hostile"},
			{"speaker": "ghost", "text": "這次先別談錢。把你在倉庫找到的那行念給我聽，跳過名字。", "requires_flag": "ghost_willing_to_talk", "requires_missing_flags": ["ghost_remote_contacted", "ghost_identity_resolved", "ghost_trace_verified"], "set_flag": "ghost_remote_contacted"},
			{"speaker": "ghost", "text": "你在月台讓我看過那個標記。這裡只有我們兩個，說吧，倉庫裡還剩什麼？", "requires_flag": "ghost_encounter_resolved", "requires_missing_flags": ["ghost_remote_contacted", "ghost_identity_resolved", "ghost_trace_verified", "ghost_antagonized", "ghost_willing_to_talk"], "set_flag": "ghost_remote_contacted"},
			{"speaker": "narrator", "text": "你把倉庫清單上的採樣時間抄到通行紀錄旁。兩個時間重疊。採樣室和刷卡的地方隔了兩棟大樓。"},
			{"speaker": "narrator", "text": "私人頻道已關。你把兩個時間打進申訴欄，公用話機忽然響了。", "requires_flag": "ghost_identity_exposed"},
			{
				"speaker": "ghost", "text": "他們把我固定在椅子上，照樣有人拿我的名字去領薪水。凱，兩張紙攤在你面前，你會怎麼寫？", "mood": "revealed", "next": "end",
				"choices": [
					{"text": "同一時間出現在兩地，先查身份是否被轉用。", "next": "trace_verify"},
					{"text": "有他的編號，就能證明他親自運送受害者。", "next": "trace_wrong"},
					{"text": "先保留疑問，稍後回查。", "next": "end"}
				]
			},
			{
				"speaker": "narrator", "text": "編號只證明系統接受了這個身份。名單上的提取時間，反而與現場出勤矛盾。要指認一個人，還缺少獨立紀錄。", "label": "trace_wrong", "next": "end",
				"choices": [
					{"text": "回到時間與終端紀錄交叉核對。", "next": "trace_verify"},
					{"text": "先離開。", "next": "end"}
				]
			},
			{"speaker": "narrator", "text": "你核對兩台終端各自簽署的時間摘要，保留來源與矛盾。這能證明身份被重複使用，還不能辨認使用者。", "label": "trace_verify", "evidence_source": "核對兩台終端的時間摘要", "give_evidence": "ghost_identity_trace", "set_flag": "ghost_trace_verified"},
			{"speaker": "ghost", "text": "別再把那串數字當成我。身份的事說定後，再回來一次；我要知道你拿它做了什麼。", "next": "end", "mood": "cautious", "requires_missing_flags": ["ghost_identity_resolved"]},
			{"speaker": "ghost", "text": "你答應把名字留在這裡。我還有一次能接線的機會，等你想好再打過來。", "requires_flag": "ghost_protected", "next": "end"},
			{"speaker": "ghost", "text": "我在公用線等你。把市場給你的通行資格拿來。這一次，輪到你告訴我願意丟掉什麼。", "requires_flag": "ghost_identity_exposed", "next": "end"}
		],

		"ch2_ghost_followup": [
			{"dialogue_bgm": "ghost_line", "speaker": "narrator", "text": "通風管裡傳出兩下敲擊。排水泵停了，公用話機接進一條臨時線路。"},
			{"speaker": "ghost", "text": "你沒有把名字送出去。退役貨梯旁還有一道維修門，我能從裡面替你接通一次。要核對暗號，不能把鑰匙交給別人。", "mood": "cautious", "requires_decisions": {"ghost_identity_choice": "protect"}},
			{"speaker": "ghost", "text": "市場剛更新了我的藏身處。你換來的企業身份還能開門。若要我搭線，把那份通行資格作廢，把註銷回執留下。身份已經外流，這只能少開一扇追我的門。", "mood": "hostile", "requires_decisions": {"ghost_identity_choice": "expose"}},
			{
				"speaker": "narrator", "text": "你選擇如何回應這通電話。", "next": "end",
				"choices": [
					{"text": "接受一次接應，保留匿名聯繫。", "next": "followup_protect", "requires_decisions": {"ghost_identity_choice": "protect"}, "set_decision": {"ghost_followup_choice": "protected"}, "set_flags": ["ghost_followup_resolved", "ghost_relay_ready"], "evidence_source": "保密後，幽靈在離線頻道交付的接應器", "give_evidence": "ghost_relay_token"},
					{"text": "註銷企業捷徑，保留交易證據，請求有限接應。", "next": "followup_repair", "requires_decisions": {"ghost_identity_choice": "expose"}, "set_decision": {"ghost_followup_choice": "repaired"}, "set_flags": ["ghost_followup_resolved", "ghost_repaired", "ghost_relay_ready"], "evidence_source": "幽靈核對企業資格註銷回執後，透過公用線安排的有限接應", "give_evidence": "ghost_relay_token"},
					{"text": "保留企業捷徑，接受失去他的接應。", "next": "followup_refuse", "requires_decisions": {"ghost_identity_choice": "expose"}, "set_decision": {"ghost_followup_choice": "refused"}, "set_flag": "ghost_followup_resolved"},
					{"text": "還沒決定，先離開。", "next": "end"}
				]
			},
			{"speaker": "ghost", "text": "先把接應器對上維修排程。進門以後，我還能替你守一次。帶人出去，或者送一份檔案，你自己挑。", "next": "end", "mood": "cautious", "label": "followup_protect"},
			{"speaker": "ghost", "text": "註銷回執收到了。我只接這一次，不替你作證，也不告訴你新住址。別把這把接應器寫成我原諒了你。", "next": "end", "mood": "hostile", "label": "followup_repair"},
			{"speaker": "ghost", "text": "那就別再敲這條管子。你留下了通行資格，沒有留下等你的人。", "next": "end", "mood": "hostile", "label": "followup_refuse"}
		],

		"ch3_hq_entry": [
			{"speaker": "narrator", "text": "地下第十層，退役資料中心的前室。真正的內門仍然上鎖。你帶來的線索，決定了哪一種敲門方式會得到回應。"},
			{"speaker": "kai", "text": "採樣和刷卡時間重疊的那串編號也在這裡。我在它旁邊畫了個小叉。門會認號碼，認不出是誰站在門口。", "requires_evidence": "ghost_identity_trace"},
			{"speaker": "kai", "text": "三點，兩高一低。把倉庫那張拓印按在門板上，鉚釘正好從紙裡凸出來。", "requires_flag": "hatch_print_done"},
			{"speaker": "kai", "text": "螢幕叫出一個舊名字。我摸到口袋裡那排缺齒，在通行紀錄旁寫下「持卡人未核實」。", "requires_flag": "locker_tag_done"},
			{
				"speaker": "narrator", "text": "選擇進入方式。", "next": "end",
				"choices": [
					{"text": "插入幽靈的離線接應器，核對維修暗號。", "next": "entry_ghost", "requires_flag": "ghost_relay_ready", "requires_evidence": "ghost_relay_token"},
					{"text": "使用身份交易留下的企業通行紀錄。", "next": "entry_corporate", "requires_flag": "ghost_identity_exposed", "requires_missing_flags": ["ghost_repaired"]},
					{"text": "自行比對倉庫排程與前室維修表。", "next": "entry_independent"},
					{"text": "沿拓印和螺旋找三號門，自己核對排程。", "next": "entry_marks", "requires_flags": ["hatch_print_done", "wall_stamp_done"]},
					{"text": "先留在前室整理證據。", "next": "end"}
				]
			},
			{
				"speaker": "ghost", "text": "接應器閃兩次短光。排程寫著「三號門，排水停機後開啟」。你要回送哪個訊號？", "mood": "cautious", "label": "entry_ghost", "next": "end",
				"choices": [
					{"text": "三號門，等待排水指示熄滅。", "next": "entry_ghost_ok"},
					{"text": "直接重播上一班貨梯的通行訊號。", "next": "entry_ghost_wrong"}
				]
			},
			{
				"speaker": "ghost", "text": "舊訊號會把你送到監控門。我還在這頭，重對一次。", "mood": "hostile", "label": "entry_ghost_wrong", "next": "end",
				"choices": [
					{"text": "核對三號門與排水燈。", "next": "entry_ghost_ok"},
					{"text": "先拔下接應器。", "next": "end"}
				]
			},
			{"speaker": "narrator", "text": "三號維修門開了。幽靈還能守一次撤離或原件傳輸窗口。進去後可在總部安排；另一件事由你自己核對。這條線不攜帶任何人的證詞。", "next": "end", "label": "entry_ghost_ok", "set_flag": "hq_entry_resolved", "set_decision": {"hq_entry_route": "ghost"}},
			{
				"speaker": "narrator", "text": "通行紀錄使用的是被轉售的身份。系統會保留本次出勤；你可以進去，但不能再聲稱沒有使用過它。", "label": "entry_corporate", "next": "end",
				"choices": [
					{"text": "確認留下使用紀錄，開啟企業內門。", "next": "entry_corporate_ok"},
					{"text": "不用這個身份，改查維修表。", "next": "entry_independent"}
				]
			},
			{"speaker": "narrator", "text": "內門放行，螢幕多出一筆冒用身份的出勤。你保存原始回執，日後公開案件時也必須交代這一筆。", "next": "end", "label": "entry_corporate_ok", "set_flag": "hq_entry_resolved", "set_decision": {"hq_entry_route": "corporate"}},
			{
				"speaker": "narrator", "text": "倉庫日記記著三號排水泵停機。前室維修表則把同一時段標成無人檢修；一般貨梯仍在上傳乘員資訊。", "label": "entry_independent", "next": "end",
				"choices": [
					{"text": "比對停機時段，使用三號維修入口。", "next": "entry_independent_ok"},
					{"text": "貨梯能動，直接搭貨梯下去。", "next": "entry_independent_wrong"},
					{"text": "稍後再核對。", "next": "end"}
				]
			},
			{
				"speaker": "narrator", "text": "貨梯顯示需要有效企業身份。能運作不代表無人監控。你退回前室，維修表仍在。", "label": "entry_independent_wrong", "next": "end",
				"choices": [
					{"text": "重新比對排水泵的停機時段。", "next": "entry_independent_ok"},
					{"text": "暫時離開面板。", "next": "end"}
				]
			},
			{"speaker": "narrator", "text": "你把兩份時刻記在紙上，等到排水燈熄滅才開門。沒有人替你守著回程，你得自己記住出口。", "next": "end", "label": "entry_independent_ok", "set_flag": "hq_entry_resolved", "set_decision": {"hq_entry_route": "independent"}},
			{
				"speaker": "kai", "text": "三個鉚釘、半個螺旋。維修線在一排櫃子底下拐彎。遠處那部貨梯亮了，上方的三號泵還在震。", "label": "entry_marks", "next": "end",
				"choices": [
					{"text": "等三號泵停下，核對前室排程再進去。", "next": "entry_marks_ok"},
					{"text": "先退回前室。", "next": "end"}
				]
			},
			{"speaker": "narrator", "text": "震動一停，地上的箭頭便露了出來。你把前室排程和日記夾在一起，在紙背畫下回程的彎道，獨自推門。", "label": "entry_marks_ok", "set_flags": ["hq_entry_resolved", "hq_marks_used"], "set_decision": {"hq_entry_route": "independent"}, "next": "end"}
		],

		"ch3_verify_public_sources": [
			{"speaker": "zhao_ming", "text": "這本帳把不同攤位的貨列在同一頁。用它找批次就好，別讓同一本帳替自己作證。", "mood": "determined", "requires_evidence": "trade_ledger"},
			{"speaker": "zhao_ming", "text": "這裡是另一組人保管的稽核紀錄。左邊有核准時間，右邊是付款批次，底下還有設備自己簽的時間。"},
			{
				"speaker": "narrator", "text": "你要用哪種方式確認這三份核心證據？", "next": "end",
				"choices": [
					{"text": "三份文件都用同一張摘要背書。", "next": "sources_wrong"},
					{"text": "逐筆核對授權、付款與設備時間，再封存來源。", "next": "sources_verified"},
					{"text": "先回查資料。", "next": "end"}
				]
			},
			{
				"speaker": "zhao_ming", "text": "同一個人抄錯一次，三張表就一起錯了。拿原件分別對照獨立保管的授權、付款和設備紀錄。", "mood": "conflicted", "label": "sources_wrong", "next": "end",
				"choices": [
					{"text": "改用獨立稽核紀錄逐筆核對。", "next": "sources_verified"},
					{"text": "先離開。", "next": "end"}
				]
			},
			{"speaker": "zhao_ming", "text": "批次對上了。把三個原件的位置和核對方法都封進去。換一個人來查，也能從頭對一遍。", "next": "end", "mood": "sincere", "label": "sources_verified", "set_flag": "public_sources_verified"}
		],

		"ch3_review_public_record": [
			{"speaker": "narrator", "text": "目前需要列入的行動紀錄：", "show_public_record": true},
			{
				"speaker": "zhao_ming",
				"text": "看清楚再簽。查案時做過的事，也要放進這份紀錄。有人會逐條問你，當時還有沒有別的辦法。",
				"mood": "determined"
			},
			{
				"speaker": "zhao_ming",
				"text": "附頁上的每一筆都會有人問。做過補救就把回執放在旁邊，我們連原來那一筆一起交。",
				"mood": "conflicted",
				"requires_public_liability": true
			},
			{
				"speaker": "zhao_ming",
				"text": "目前沒有需要補列的交易與資料外流。保留來源、署名與交接責任；合作也不是免於追問的保證。",
				"mood": "sincere",
				"requires_public_liability": false
			},
			{
				"speaker": "narrator",
				"text": "確認本次紀錄。若之後又改變迴響或資料的處置，送出前必須回來更新。",
				"choices": [
					{
						"text": "如實列入全部行動，確認最新紀錄。",
						"next": "record_confirm"
					},
					{
						"text": "暫不簽署，先返回調查。",
						"next": "end"
					}
				],
				"next": "end"
			},
			{
				"speaker": "narrator",
				"text": "紀錄保留了這一刻的行動清單。原件核驗與自我交代都完成後，才能在屋頂選擇公開。",
				"next": "end",
				"label": "record_confirm",
				"review_public_record": true
			}
		],

		# --- Endings ---
		"ending_a_justice": [
			{"speaker": "narrator", "text": "舉報附件有兩個時間欄。趙明分開送出通聯與錄影保管紀錄的調閱單，簽名處都還空著。", "requires_flag": "call_nodes_compared"},
			{"speaker": "zhao_ming", "text": "你圈出的兩枚簽章我看到了。公司准許執行的那份放第一頁；當事人的同意，我們另列一欄。", "requires_flag": "card_read_authorization_order"},
			{"speaker": "narrator", "text": "市政端的錯誤轉介已暫停，人工受理留下可追查的簽收。案件公開之後，調查人員開始核對其他被退回的撤回申請。", "requires_decisions": {"archive_route": "frozen"}},
			{"speaker": "narrator", "text": "沒有真人資料的測試代碼，將調查帶到實驗室覆核站。市政窗口已改成人工受理；接收站的管理責任成為後續調查的一部分。", "requires_decisions": {"archive_route": "observed"}},
			{"speaker": "narrator", "text": "蕭博士的供述與三段時間紀錄被一併提交。它沒有取代核心原件，也沒有讓其他管理者免於說明。", "requires_decisions": {"xiao_accountability": "admitted"}},
			{"speaker": "narrator", "requires_flag": "ghost_repaired", "text": "幽靈確認維修門已關閉，卻拒絕加入舉報。他提供過有限接應，沒有撤回你出賣身份的紀錄。", "requires_decisions": {"hq_entry_route": "ghost"}},
			{"speaker": "narrator", "text": "幽靈給的接應器留在袋底，沒有啟用。你把註銷回執和當初賣掉他身分的那筆交易放在一起，證人欄空著。", "requires_flag": "ghost_repaired", "requires_decisions": {"hq_entry_route": "independent"}},
			{"speaker": "narrator", "text": "你與趙明把封存原件放入離線保管箱，公開副本另行交接。", "show_cg": "cg_public_evidence_handover", "sfx": "res://assets/audio/sfx/handover_confirm.ogg"},
{"speaker": "narrator", "text": "蕭博士承認了本地接收序號。紀錄保留這段說明，沒有把尚未核對的撤回時間寫成已證實的認罪。", "requires_decisions": {"xiao_accountability": "local_only"}},
{"speaker": "narrator", "text": "離開核心後，那句「把我帶出去」仍混進你的內語。你曾授權提示通道接入；現在每次作答前，都得先分清是哪個聲音。這份連線沒有替你作出最後選擇。", "min_erosion": 85, "requires_decisions": {"echo_intrusion": "allowed"}},
{"speaker": "narrator", "text": "你親自說出取證經過，仍記得美玲第一次敲門的聲音。", "max_erosion": 29},
{"speaker": "narrator", "text": "作證時，你得翻開筆記才能排出那幾天的順序。證據完整，記憶卻已有空白。", "min_erosion": 30, "max_erosion": 59},
{"speaker": "narrator", "text": "趙明接下原件與交接紀錄。你坐在證人席，認得紙上的簽名，卻想不起美玲第一次來找你的模樣；公開的真相沒有填回那段空白。", "min_erosion": 60},
			{"speaker": "narrator", "text": "【正義之光・共同作證】趙明在你旁邊簽名。來源與交接都有各自負責的人；沒有人替另一個人承諾免於追責。", "requires_public_liability": false},
			{"speaker": "narrator", "text": "【正義之光・帶罪揭露】你把列在自己名下的行動紀錄一併交出。調查者收下企業罪證，也約了下一次向你詢問的時間。", "requires_public_liability": true},
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "趙明送出署名舉報包。媒體收到遮蔽受害者私密內容的副本，調查者則能核驗封存原件。你們各自的行動紀錄也附在後面。"
			},
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "授權、付款與技術報告彼此印證。蕭博士被拘捕，正和科技無法再把一切推給地下承包商。回聲網路的核心節點被查封，追查仍在繼續。"
			},
			{"speaker": "narrator", "requires_decisions": {"snake_guarantee": "named", "accepted_snake_deal": true}, "requires_flag": "snake_reply_checked", "text": "聽證席上，有人舉起拒保回條。你請他把前一頁也念出來。那一頁寫著，第一份副本是你交出去的。"},
			{"speaker": "narrator", "requires_decisions": {"snake_guarantee": "named", "rejected_snake_deal": true}, "requires_flag": "snake_reply_checked", "text": "記者拿著行情表問你賣了什麼。你把拒保回條攤在鏡頭前，讓他拍清楚空白的貨號欄。"},
			{"speaker": "narrator", "requires_decisions": {"snake_guarantee": "private"}, "requires_flag": "snake_reply_checked", "text": "聽證員問，誰願意替那通電話作證？你說沒有。那一欄最後只留下「未能核實」，沒有她的名字。"},
			{"speaker": "narrator", "requires_decisions": {"ajie_shift": "appeal"}, "text": "勞工窗口核過交班時間，店裡補發了代班的薪水。阿傑仍沒排回夜班。他和那孩子在清晨的麵攤各付各的。"},
			{"speaker": "narrator", "requires_decisions": {"ajie_shift": "log"}, "text": "調查員去酒吧調班表，代班的孩子掏出自己的存根，保住了這週的工錢。舊的那一晚，店裡仍不認帳。"},
			{"speaker": "narrator", "requires_decisions": {"family_greeting": "taps"}, "text": "醫院走廊擠滿了記者。這回是浩然先敲了兩下。美玲把沒說完的話嚥回去，跟著他從另一頭離開。"},
			{"speaker": "narrator", "requires_decisions": {"family_greeting": "kitchen"}, "text": "電視正在播第一次聽證。浩然把音量調到零，坐回廚房。冰箱嗡地響起，美玲端著兩碗麵，挨著他坐下來。"},
			{"speaker": "narrator", "requires_decisions": {"hao_ran_reply": "paper"}, "text": "調查員約了第一次面談。浩然把借來的牌子翻到「休息」，對方收起表格，把下次的日期留給他填。"},
			{"speaker": "narrator", "requires_decisions": {"hao_ran_reply": "phone"}, "text": "調查員來電約談時，浩然已經把那個時段留給了陳醫師。他第一次自己回撥，請對方另約時間。"},
			{
				"speaker": "narrator", "name": "", "portrait_side": "left", "requires_flag": "ghost_protected",
				"text": "幽靈的匿名證詞留在紀錄中，身份沒有出現在新聞上。他只傳回一句話：「這次，名字還是我的。」"
			},
			{
				"speaker": "narrator", "name": "", "portrait_side": "left", "requires_flag": "ghost_identity_exposed", "requires_missing_flags": ["ghost_repaired"],
				"text": "幽靈沒有在證人席出現。公開真相沒有替你抹去那筆身份交易，也不能保證他已經找到新的藏身處。"
			},
			{
				"speaker": "narrator", "name": "", "portrait_side": "left", "requires_flag": "released_echo_ai",
				"text": "舉報副本有了遮蔽，先前被你釋放的原始記憶卻仍在外部流傳。揭發企業，沒有取消受害者向你追問同意的權利。"
			},
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "浩然回到了美玲身邊。復健的日子還長，她在行事曆上記下了下一次回診的時間。"
			},
			{"speaker": "narrator", "requires_flag": "counter_receipt_ready", "text": "美玲拿到第一張回執。上面寫著「已受理異議」，下面是今天的日期。她請窗口再蓋一次章，這次把兩張都收進自己的包裡。"},
			{"speaker": "narrator", "requires_flag": "empty_seat_done", "text": "聽證席上，有人把第三張椅子圈成了同夥。你把器材費那一行念給他聽。筆尖停了停，紀錄員劃掉一個名字，改寫「空椅」。"},
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "雨還在下。但今晚的霓虹燈，看起來比往常明亮了一些。"
			},
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "[結局A — 正義之光]\n\n回到偵探辦公室，與美玲和浩然見面。"
			}
		],

		"ending_b_grey_deal": [
			{"speaker": "kai", "text": "我把授權令折回簽名那一頁。我的交易可以換照護，那張公司的簽名仍不能代浩然點頭。", "requires_flag": "card_read_authorization_order"},
			{"speaker": "narrator", "text": "回診室裡，浩然把預約單折成四折，壓在水杯下面。美玲問他冷不冷，他搖頭，自己把椅子挪離出風口。", "show_cg": "cg_ending_b_care", "sfx": "res://assets/audio/sfx/handover_confirm.ogg"},
{"speaker": "narrator", "text": "離開核心後，那句「把我帶出去」仍混進你的內語。你曾授權提示通道接入；現在每次作答前，都得先分清是哪個聲音。這份連線沒有替你作出最後選擇。", "min_erosion": 85, "requires_decisions": {"echo_intrusion": "allowed"}},
{"speaker": "narrator", "text": "交易簽下後，你還記得自己答應與放棄了什麼，沒有記憶缺口可以替你卸責。", "max_erosion": 29},
{"speaker": "narrator", "text": "你把交易條款另外抄了一份。每次接到回診通知，都先核對紙上的字，才敢回答。", "min_erosion": 30, "max_erosion": 59},
{"speaker": "narrator", "text": "對方把義眼維護排入下一次談判。你請陳醫師保留離線評估，仍得面對記憶破碎讓自己更容易依賴交易窗口的事實。", "min_erosion": 60},
			{"speaker": "hao_ran", "requires_decisions": {"grey_care_terms": "independent"}, "text": "下次能換近一點的地方嗎？我不想每回都讓她請假。"},
			{"speaker": "mei_ling", "requires_decisions": {"grey_care_terms": "independent"}, "text": "能。我明天問那間診所。費用照回執走，你先把水喝了。"},
			{"speaker": "narrator", "requires_decisions": {"grey_care_terms": "corporate"}, "text": "美玲想換一個較近的回診點。櫃檯把預約單推回來，指著指定窗口那一欄。她收起單子，重新翻自己的班表。"},
			{"speaker": "narrator", "text": "浩然等到下一班轉運，帶走一式三份的紙本交接。回診如何付費仍受你談定的交易條款約束，交接方式本身沒有買來自由。", "requires_decisions": {"recovery_channel": "paper"}},
			{"speaker": "narrator", "text": "指定醫師收到浩然逐項同意的接收資料，承包商沒有列在收件者內。這次傳送完成即移除路由，後續照護仍須重新取得同意。", "requires_decisions": {"recovery_channel": "direct"}},
			{"speaker": "narrator", "requires_decisions": {"market_claim_resolution": "pledge", "memory_trade_method": "refuse"}, "text": "市場給的優先預約派上用場，浩然較早排到企業承包的照護。你沒有欠過那筆樣本債，這是拿他人的聯絡路由換來的新交易。"},
			{"speaker": "narrator", "requires_decisions": {"market_claim_resolution": "pledge", "memory_trade_method": "intrude"}, "text": "你用路由換來的優先預約已排入照護。入侵留下的裝置識別仍未消失；一份新合約不能清掉上一條追蹤線。"},
			{"speaker": "narrator", "requires_decisions": {"grey_care_terms": "independent"}, "text": "你把限制追討的回執附進交易。第三方接手照護經費，浩然能在指定企業之外回診。你守住了這個出口，仍付出沉默與核心證據的代價。"},
			{"speaker": "narrator", "requires_decisions": {"grey_care_terms": "corporate"}, "text": "企業指定了浩然的回診窗口。補助已撥下，聯絡限制也一同生效。你換到撤離與照護，卻留下企業能持續施力的入口。"},
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "浩然已經離開維持椅。你仍選擇用沉默和核心證據換取後續照護、撤離保障與離開九龍延伸區的錢。救援是真實的，交易也是真實的。"
			},
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "蕭博士的實驗室被「意外」摧毀，但技術可能已經被備份。正和科技依然掌權。回聲網路只是換了個名字繼續運作。"
			},
			{"speaker": "narrator", "requires_decisions": {"snake_guarantee": "named"}, "requires_flag": "snake_reply_checked", "text": "合約簽完第三天，對方補寄一張保證書。你的名字已經印在上面。你把拒保回條影印一份，夾在最前面，原封寄回。"},
			{"speaker": "narrator", "requires_decisions": {"snake_guarantee": "private"}, "requires_flag": "snake_reply_checked", "text": "合約簽完第三天，對方又約你喝茶，問能不能介紹替晶片估價的人。你把桌上的杯墊攤平，說這一筆不談。"},
			{"speaker": "narrator", "requires_decisions": {"ajie_shift": "appeal"}, "text": "申訴還在等覆核，阿傑的夜班已經換了人。他在早餐店端盤子，第一筆薪水先墊給了那個孩子。扣薪單還沒撤。"},
			{"speaker": "narrator", "requires_decisions": {"ajie_shift": "log"}, "text": "酒吧換了新承包商，代班的孩子靠手上那聯存根領到最後一週的薪水。最早被扣掉的那一晚，沒人再提。"},
			{"speaker": "narrator", "requires_decisions": {"family_greeting": "taps"}, "text": "回診時，櫃檯把問卷推給美玲。她敲了兩下，把筆擱在中間。浩然接過去，自己勾了「今天不想談」。"},
			{"speaker": "narrator", "requires_decisions": {"family_greeting": "kitchen"}, "text": "候診室的電視反覆播放正和科技的廣告。美玲撥回家裡，讓浩然戴上耳機。冰箱的馬達一路陪他等到叫號。"},
			{"speaker": "narrator", "requires_decisions": {"hao_ran_reply": "paper"}, "text": "床頭的牌子翻到「休息」。美玲替浩然把今天剩下的訪客都送走，連來拍照的補助代表也留在門外。"},
			{"speaker": "narrator", "requires_decisions": {"hao_ran_reply": "phone"}, "text": "回診結束，浩然自己撥給陳醫師。聽了半分鐘風扇，他才敢說，今天在診間，有一句話他沒聽明白。"},
			{"speaker": "narrator", "requires_flag": "proxy_order_ready", "text": "照護中心送來第一份同意書，工號照例填了兩遍。你指著合約新添的那一行。隔天，浩然收到一個蓋著「代簽退件」的空信封，和一張等他親簽的白紙。"},
			{"speaker": "narrator", "requires_flag": "empty_seat_done", "text": "對方要你替包廂裡的第三名客人簽保密書。你把空椅那欄的器材費圈給他看。他抽走一頁。少簽了一個名字，剩下的條款還是厚到要用兩隻手接。"},
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "你看著鏡中的自己，想起了離開正和科技時的那個理想主義者。他還在嗎？還是已經被這座城市改變了？"
			},
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "雨還在下。它從來沒停過。"
			},
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "[結局B — 灰色交易]\n\n回到偵探辦公室，與美玲和浩然見面。"
			}
		],

		"ending_c_memory_rebirth": [
			{"speaker": "kai", "text": "我把迴響的匯入順序抄在紙邊。明天醒來，就算先想起某一天，也還能問：那天真的比較早嗎？", "requires_flag": "card_read_echo_ai_log"},
{"speaker": "narrator", "text": "融合之前，你就已允許迴響進入提示通道。醒來後的紀錄把這次接入與後來的恢復同意分開列出；那句曾打斷你思緒的話，也原樣留著，沒有改寫成你自己的願望。", "min_erosion": 85, "requires_decisions": {"echo_intrusion": "allowed"}},
{"speaker": "narrator", "text": "融合開始前，你仍能辨認那段偵探生活；把它交出去，是清醒時作出的選擇。", "max_erosion": 29},
{"speaker": "narrator", "text": "融合開始前，你先對照筆記，分出已經遺失與即將改變的片段。那些空白不是這一刻才出現。", "min_erosion": 30, "max_erosion": 59},
{"speaker": "narrator", "text": "融合開始前，你已經需要別人提醒最近幾天的事情。恢復舊記憶不會自動找回侵蝕留下的缺口；醒來的人仍要從留下的來源重新認識這段生活。", "min_erosion": 60},
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "你選擇讓迴響恢復舊記憶。被剪開的片段重新連接：你曾調查正和科技，也被列為記憶覆寫技術的早期成功案例。「揭發腐敗後離職」只是留下來的那一層說法。"
			},
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "你想起自己曾參與維護蕭博士的原型，也曾調查它。測試紀錄把你的角色寫成成功案例，卻剪掉了撤回同意的片段。恢復記憶沒有替參與過的傷害開脫，也沒有讓被覆寫變得合理。"
			},
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "記憶如潮水般湧回。工程室、調查室、測試椅交疊在一起。成為偵探後的記憶——接下美玲的委託、在雨中奔走、在深淵酒吧的夜晚——卻像沙子一樣從指間滑落。"
			},
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"show_cg": "cg_ending_c_awakening",
				"text": "你睜開眼睛，無法再確定那些偵探時期的經歷是否屬於自己。浩然已安全撤離，罪證與你的兩次同意仍留在離線紀錄中。它們不能替醒來的人回答自己是誰。"
			},
			{"speaker": "narrator", "text": "醒來後，你面前多了一份能逐項核對的生活紀錄。美玲圈出自己在場的部分，別人的轉述另列；空白仍是空白。你可以不相信它，再從來源開始問。", "requires_decisions": {"continuity_record": "shared"}},
			{"speaker": "mei_ling", "text": "我不會要求你照著這本子演回原來的樣子。今天你想知道哪一件，我們就從那一件開始。", "requires_decisions": {"continuity_record": "shared"}},
			{"speaker": "narrator", "text": "桌邊留著一封寫給自己的密封信。你認得筆跡，卻不確定認不認得寫信的人；要不要拆開，由現在的你決定。案件原件另存，沒有和私信綁在一起。", "requires_decisions": {"continuity_record": "private"}},
			{
				"speaker": "narrator", "name": "", "portrait_side": "left",
				"text": "美玲把水放在你伸手能碰到的地方，沒有替你拿起來。你問她的名字。她答了，又把椅子拉近一點。"
			},
			{"speaker": "narrator", "requires_decisions": {"family_greeting": "taps"}, "text": "美玲在床沿敲了兩下。你不知道該接哪一句。她等了一會兒，自己把整首生日歌唱完。"},
			{"speaker": "mei_ling", "requires_decisions": {"family_greeting": "kitchen"}, "text": "你教過我一件事。有人醒來，不知道該跟他說什麼，就讓他聽聽家裡的聲音。凱，你想聽雨，還是想聽我家那台破冰箱？"},
			{"speaker": "narrator", "requires_decisions": {"hao_ran_reply": "paper"}, "text": "浩然把一塊兩面都有字的牌子掛到你的床欄上。你把它翻到「休息」。房裡的人都輕輕走了出去。"},
			{"speaker": "narrator", "requires_decisions": {"hao_ran_reply": "phone"}, "text": "浩然借你聽了一會兒電話。那頭的人沒考你記不記得他，只讓一台喀啦作響的風扇陪你，直到你先說了聲「喂」。"},
			{"speaker": "narrator", "requires_decisions": {"snake_guarantee": "named"}, "requires_flag": "snake_reply_checked", "text": "抽屜裡壓著一張拒保回條。字跡有點陌生。你順著自己的名字往上讀，第一次知道，原來你曾經對誰說過不。"},
			{"speaker": "narrator", "requires_decisions": {"snake_guarantee": "private"}, "requires_flag": "snake_reply_checked", "text": "你不記得那間酒吧。手指卻知道，杯墊要先攤平，才能數清楚上面有幾格。"},
			{"speaker": "narrator", "requires_decisions": {"ajie_shift": "appeal"}, "text": "幾天後，一張申訴通知寄來。你認得自己的簽名，卻想不起交班那晚。阿傑獨自到場，帶著原表申請複查。"},
			{"speaker": "narrator", "requires_decisions": {"ajie_shift": "log"}, "text": "辦公室收到一本雙聯交班簿。封面貼了張便條。「第一聯留給你，第二聯給明天的你。深淵夜班敬上。」你在第一行寫了今天的日期。"},
			{"speaker": "narrator", "requires_flag": "offline_test_ready", "text": "浩然把方鍵擱進你手裡。紙袋上是你的字。「播之前，先問我。」他等你點頭才按下去。你試著停了兩次，第三次才讓那一小段雨聲放完。"},
			{"speaker": "narrator", "requires_flag": "empty_seat_done", "text": "你盯著照片裡的空椅，想了很久，那天自己是不是也在場。翻到背面，有人歪歪地寫了「器材費」。你對著那三個字，慢慢認出了自己的筆跡。"},
			{
				"speaker": "narrator",
				"text": "[結局C — 記憶重生]\n\n回到偵探辦公室，與美玲和浩然見面。"
			}
		],
	}
