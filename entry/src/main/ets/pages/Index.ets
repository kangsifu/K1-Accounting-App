import { promptAction } from '@kit.ArkUI';

// --- 1. 数据模型定义 ---
class Record {
  id: number = 0;
  type: 'expense' | 'income' = 'expense'; // 支出或收入
  amount: number = 0;
  category: string = '';
  date: Date = new Date();
  note: string = '';
  accountId: string = '';
}

class Account {
  id: string = '';
  name: string = '';
  balance: number = 0;
  icon: string = ''; // 简单起见，用文字或emoji代替
}

// --- 2. 主页面入口 ---
@Entry
@Component
struct AccountingApp {
  // 当前激活的 Tab 索引
  @State currentIndex: number = 0;

  // 模拟数据库：账单列表
  @State records: Record[] = [
    { id: 1, type: 'expense', amount: 25, category: '餐饮', date: new Date(), note: '午饭', accountId: 'wechat' },
    { id: 2, type: 'income', amount: 5000, category: '工资', date: new Date(), note: '11月工资', accountId: 'card' },
    { id: 3, type: 'expense', amount: 120, category: '交通', date: new Date(), note: '打车', accountId: 'alipay' }
  ];

  // 模拟数据库：账户列表
  @State accounts: Account[] = [
    { id: 'wechat', name: '微信零钱', balance: 200.50, icon: '🟢' },
    { id: 'alipay', name: '支付宝', balance: 1500.00, icon: '🔵' },
    { id: 'card', name: '招商银行', balance: 15000.00, icon: '🔴' },
    { id: 'cash', name: '现金', balance: 50.00, icon: '💵' }
  ];

  // 计算总资产
  getNetWorth(): number {
    return this.accounts.reduce((sum, acc) => sum + acc.balance, 0);
  }

  build() {
    Tabs({ barPosition: BarPosition.End, index: this.currentIndex }) {
      // --- 模块 1：记账 (核心输入) ---
      TabContent() {
        RecordInputView({
          onSave: (record: Record) => {
            // 保存逻辑：添加到数组
            this.records.unshift(record);
            // 更新对应账户余额（简单逻辑）
            let accIndex = this.accounts.findIndex(a => a.id === record.accountId);
            if (accIndex >= 0) {
              if (record.type === 'expense') this.accounts[accIndex].balance -= record.amount;
              else this.accounts[accIndex].balance += record.amount;
            }
            promptAction.showToast({ message: '记账成功！' });
          },
          accounts: this.accounts
        })
      }
      .tabBar(this.TabBuilder('记账', 0, $r('app.media.startIcon')))

      // --- 模块 2：明细 (账单流水) ---
      TabContent() {
        DetailListView({ records: this.records })
      }
      .tabBar(this.TabBuilder('明细', 1, $r('app.media.startIcon')))

      // --- 模块 3：统计 (图表) ---
      TabContent() {
        StatisticsView({ records: this.records })
      }
      .tabBar(this.TabBuilder('统计', 2, $r('app.media.startIcon')))

      // --- 模块 4：资产 (账户管理) ---
      TabContent() {
        AssetsView({ accounts: this.accounts, netWorth: this.getNetWorth() })
      }
      .tabBar(this.TabBuilder('资产', 3, $r('app.media.startIcon')))
    }
    .onChange((index) => {
      this.currentIndex = index;
    })
  }

  // 自定义 Tab 样式
  @Builder TabBuilder(title: string, targetIndex: number, selectedImg: Resource) {
    Column() {
      Text(title)
        .fontColor(this.currentIndex === targetIndex ? '#007DFF' : '#999')
        .fontSize(16)
        .fontWeight(this.currentIndex === targetIndex ? 500 : 400)
    }
    .width('100%')
    .height(50)
    .justifyContent(FlexAlign.Center)
  }
}

// --- 子组件 1：记账输入模块 ---
@Component
struct RecordInputView {
  onSave: (record: Record) => void = () => {};
  @Prop accounts: Account[];

  @State type: 'expense' | 'income' = 'expense';
  @State amountStr: string = '';
  @State selectedCategory: string = '餐饮';
  @State selectedAccountId: string = 'wechat';
  @State note: string = '';

  // 预设分类
  categories: string[] = ['餐饮', '交通', '购物', '居住', '娱乐', '医疗'];

  build() {
    Column() {
      // 1. 收支切换
      Row() {
        Button('支出')
          .type(ButtonType.Normal)
          .backgroundColor(this.type === 'expense' ? '#FF4D4F' : '#F5F5F5')
          .fontColor(this.type === 'expense' ? '#FFF' : '#333')
          .onClick(() => this.type = 'expense')
          .width('50%')
        Button('收入')
          .type(ButtonType.Normal)
          .backgroundColor(this.type === 'income' ? '#52C41A' : '#F5F5F5')
          .fontColor(this.type === 'income' ? '#FFF' : '#333')
          .onClick(() => this.type = 'income')
          .width('50%')
      }.width('100%')

      // 2. 金额显示
      Text(this.amountStr || '0.00')
        .fontSize(40)
        .fontWeight(FontWeight.Bold)
        .padding(20)
        .width('100%')
        .textAlign(TextAlign.End)

      // 3. 账户选择
      Row() {
        Text('账户: ').fontSize(14)
        // 【修复点 1】显式指定 map 返回类型为 SelectOption
        Select(this.accounts.map((acc): SelectOption => ({ value: acc.name })))
          .selected(0)
          .value(this.accounts.find(a => a.id === this.selectedAccountId)?.name || '选择账户')
          .onSelect((index) => {
            this.selectedAccountId = this.accounts[index].id;
          })
      }.padding(10).width('100%')

      // 4. 分类选择 (简单 Grid)
      Grid() {
        ForEach(this.categories, (item: string) => {
          GridItem() {
            Text(item)
              .backgroundColor(this.selectedCategory === item ? '#E6F7FF' : '#F5F5F5')
              .fontColor(this.selectedCategory === item ? '#007DFF' : '#333')
              .padding(10)
              .borderRadius(10)
              .onClick(() => this.selectedCategory = item)
          }
        })
      }
      .columnsTemplate('1fr 1fr 1fr')
      .rowsGap(10)
      .columnsGap(10)
      .height(100)
      .padding(10)

      // 5. 备注
      TextInput({ placeholder: '备注 (如: 请客吃饭)', text: this.note })
        .onChange((value) => this.note = value)
        .padding(10)
        .margin(10)
        .backgroundColor('#F5F5F5')

      // 6. 数字键盘 (简化版 3x4)
      Grid() {
        ForEach(['1','2','3','4','5','6','7','8','9','.','0','Del'], (key: string) => {
          GridItem() {
            Button(key)
              .width('100%')
              .height(50)
              .backgroundColor('#FFF')
              .fontColor('#000')
              .onClick(() => {
                if (key === 'Del') {
                  this.amountStr = this.amountStr.slice(0, -1);
                } else {
                  this.amountStr += key;
                }
              })
          }
        })
      }
      .columnsTemplate('1fr 1fr 1fr')
      .rowsGap(5)
      .columnsGap(5)
      .backgroundColor('#EEE')
      .padding(5)
      .height(220)

      // 7. 确认按钮
      Button('记一笔')
        .width('90%')
        .height(45)
        .margin({ top: 10 })
        .onClick(() => {
          if (!this.amountStr) return;
          let newRecord: Record = {
            id: Date.now(),
            type: this.type,
            amount: parseFloat(this.amountStr),
            category: this.selectedCategory,
            date: new Date(),
            note: this.note,
            accountId: this.selectedAccountId
          };
          this.onSave(newRecord);
          this.amountStr = ''; // 重置
          this.note = '';
        })
    }
    .height('100%')
  }
}

// --- 子组件 2：明细流水 ---
@Component
struct DetailListView {
  @Prop records: Record[];

  build() {
    Column() {
      Text('本月账单流水')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .padding(15)
        .width('100%')

      List() {
        ForEach(this.records, (item: Record) => {
          ListItem() {
            Row() {
              Column() {
                Text(item.category).fontSize(16)
                Text(item.note).fontSize(12).fontColor('#999')
              }.alignItems(HorizontalAlign.Start)

              Blank()

              Column() {
                Text((item.type === 'expense' ? '-' : '+') + item.amount.toFixed(2))
                  .fontSize(16)
                  .fontColor(item.type === 'expense' ? '#333' : '#52C41A')
                  .fontWeight(FontWeight.Bold)
                Text(item.date.toLocaleTimeString()).fontSize(12).fontColor('#999')
              }.alignItems(HorizontalAlign.End)
            }
            .width('100%')
            .padding(15)
            .backgroundColor('#FFF')
            .border({ width: { bottom: 0.5 }, color: '#EEE' })
          }
        })
      }
      .width('100%')
      .layoutWeight(1)
    }
    .backgroundColor('#F9F9F9')
    .height('100%')
  }
}

// --- 子组件 3：统计图表 (简化版) ---
@Component
struct StatisticsView {
  @Prop records: Record[];

  build() {
    Column() {
      Text('收支总览 (本月)')
        .fontSize(20)
        .padding(15)

      // 1. 简单的总览面板
      Row() {
        Column() {
          Text('总支出').fontColor('#999').fontSize(12)
          Text('¥' + this.records.filter(r=>r.type==='expense').reduce((a,b)=>a+b.amount, 0).toFixed(2))
            .fontSize(20).fontWeight(FontWeight.Bold)
        }.layoutWeight(1)
        Column() {
          Text('总收入').fontColor('#999').fontSize(12)
          Text('¥' + this.records.filter(r=>r.type==='income').reduce((a,b)=>a+b.amount, 0).toFixed(2))
            .fontSize(20).fontWeight(FontWeight.Bold)
        }.layoutWeight(1)
      }
      .width('90%')
      .padding(20)
      .backgroundColor('#FFF')
      .borderRadius(10)
      .shadow({ radius: 5, color: '#DDD' })

      // 2. 模拟饼图 (使用 DataPanel 组件)
      Text('支出构成').margin({ top: 30, bottom: 10 })

      // 注意：OpenHarmony 的 Chart 较复杂，这里使用 DataPanel 模拟占比展示
      DataPanel({ values: [40, 20, 10, 30], max: 100, type: DataPanelType.Circle })
        .width(200)
        .height(200)

      Row() {
        Text('餐饮 40% ').fontColor('#FF0000').fontSize(12)
        Text('交通 20% ').fontColor('#00FF00').fontSize(12)
        Text('娱乐 30% ').fontColor('#0000FF').fontSize(12)
      }.margin({ top: 10 })

    }.width('100%').height('100%').padding(10)
  }
}

// --- 子组件 4：资产模块 ---
@Component
struct AssetsView {
  @Prop accounts: Account[];
  @Prop netWorth: number;

  build() {
    Column() {
      // 1. 净资产卡片
      Stack() {
        Column() {
          Text('净资产').fontColor('#FFF').fontSize(14).opacity(0.8)
          Text('¥ ' + this.netWorth.toFixed(2))
            .fontColor('#FFF')
            .fontSize(30)
            .fontWeight(FontWeight.Bold)
            .margin({ top: 10 })
        }
      }
      .width('90%')
      .height(120)
      .backgroundColor('#3662EC')
      .borderRadius(16)
      .margin({ top: 20, bottom: 20 })
      // 【修复点 2】使用 alignContent 替代 justifyContent
      .alignContent(Alignment.Center)

      // 2. 账户列表
      Text('我的账户').width('90%').textAlign(TextAlign.Start).fontSize(16).fontWeight(FontWeight.Bold)

      List() {
        ForEach(this.accounts, (item: Account) => {
          ListItem() {
            Row() {
              Text(item.icon).fontSize(20).margin({ right: 10 })
              Text(item.name).fontSize(16)
              Blank()
              Text('¥ ' + item.balance.toFixed(2)).fontSize(16).fontWeight(FontWeight.Bold)
            }
            .width('100%')
            .padding(15)
            .backgroundColor('#FFF')
            .borderRadius(10)
            .margin({ bottom: 10 })
          }
        })
      }
      .width('90%')
      .layoutWeight(1)

      // 3. 模拟转账入口
      Button('资产互转 (提现/充值)')
        .width('90%')
        .margin({ bottom: 20 })
        .onClick(() => {
          promptAction.showToast({ message: '转账功能待开发...' });
        })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}